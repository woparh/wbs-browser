import java.io.*;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;

/** Builds WBSDLT1 from exact APK bytes, reusing identical compressed ZIP entries. */
public final class BuildAndroidDelta {
  private static final byte[] MAGIC={'W','B','S','D','L','T','1',10};
  private static final int MAX=256*1024*1024, MAX_OPS=20000;
  record Entry(int offset,int length) {}
  record Span(int target,int base,int length) {}
  static int u16(byte[] a,int p){if(p<0||p>a.length-2)throw new IllegalArgumentException("u16 bounds");return (a[p]&255)|((a[p+1]&255)<<8);}
  static long u32(byte[] a,int p){return (long)u16(a,p)|((long)u16(a,p+2)<<16);}
  static int bounded(long n,int max) throws IOException {if(n<0||n>max)throw new IOException("ZIP bound");return (int)n;}
  static byte[] digest(byte[] a) throws Exception{return MessageDigest.getInstance("SHA-256").digest(a);}
  static Map<String,Entry> entries(byte[] a)throws IOException{
    int end=-1;
    for(int i=a.length-22;i>=Math.max(0,a.length-65557);i--)
      if(u32(a,i)==0x06054b50L && i+22+u16(a,i+20)==a.length){end=i;break;}
    if(end<0||u16(a,end+4)!=0||u16(a,end+6)!=0)throw new IOException("EOCD");
    int count=u16(a,end+10);if(count==65535||count!=u16(a,end+8))throw new IOException("ZIP64 or multidisk");
    int central=bounded(u32(a,end+16),end), size=bounded(u32(a,end+12),end-central);
    int pos=central;
    Map<String,Entry> map=new LinkedHashMap<>();
    for(int j=0;j<count;j++){
      if(pos>central+size-46||u32(a,pos)!=0x02014b50L)throw new IOException("central header");
      int n=u16(a,pos+28), extra=u16(a,pos+30), comment=u16(a,pos+32);
      int next=bounded((long)pos+46+n+extra+comment,central+size);
      int local=bounded(u32(a,pos+42),central-30), compressed=bounded(u32(a,pos+20),MAX);
      if(u32(a,local)!=0x04034b50L)throw new IOException("local header");
      int ln=u16(a,local+26),le=u16(a,local+28);
      int data=bounded((long)local+30+ln+le,central);
      if(ln!=n || compressed>central-data||!Arrays.equals(a,pos+46,pos+46+n,a,local+30,local+30+ln))throw new IOException("entry bounds");
      String name=Base64.getEncoder().encodeToString(Arrays.copyOfRange(a,pos+46,pos+46+n));
      if(map.put(name,new Entry(data,compressed))!=null)throw new IOException("duplicate entry");
      pos=next;
    }
    if(pos!=central+size)throw new IOException("central size");
    return map;
  }
  static void emit(List<Span> out,int target,int base,int len){
    if(len==0)return;
    if(!out.isEmpty()){
      Span last=out.get(out.size()-1);
      if(last.target+last.length==target&&((last.base<0&&base<0)||(last.base>=0&&base==last.base+last.length))){
        out.set(out.size()-1,new Span(last.target,last.base,last.length+len));return;
      }
    }
    out.add(new Span(target,base,len));
  }
  public static void main(String[] args)throws Exception{
    if(args.length!=3)throw new IllegalArgumentException("base.apk target.apk output.wbsdlt");
    Path oldPath=Path.of(args[0]),newPath=Path.of(args[1]),output=Path.of(args[2]);
    if(Files.size(oldPath)>MAX||Files.size(newPath)>MAX||Files.size(oldPath)<1024||Files.size(newPath)<1024)throw new IOException("APK bounds");
    byte[] base=Files.readAllBytes(oldPath),target=Files.readAllBytes(newPath);
    Map<String,Entry> oldEntries=entries(base),newEntries=entries(target);
    List<Span> matches=new ArrayList<>();
    for(var item:newEntries.entrySet()){
      Entry n=item.getValue(),o=oldEntries.get(item.getKey());
      if(o!=null&&n.length>=64&&o.length==n.length&&Arrays.equals(base,o.offset,o.offset+o.length,target,n.offset,n.offset+n.length))matches.add(new Span(n.offset,o.offset,n.length));
    }
    matches.sort(Comparator.comparingInt(Span::target));
    List<Span> ops=new ArrayList<>();int pos=0;
    for(Span match:matches){
      if(match.target<pos)throw new IOException("overlap");
      emit(ops,pos,-1,match.target-pos);emit(ops,match.target,match.base,match.length);pos=match.target+match.length;
    }
    emit(ops,pos,-1,target.length-pos);
    if(ops.size()<1||ops.size()>MAX_OPS)throw new IOException("operation count");
    MessageDigest reconstructed=MessageDigest.getInstance("SHA-256");
    long patchSize=92;
    for(Span op:ops){
      if(op.base>=0){reconstructed.update(base,op.base,op.length);patchSize+=17;}
      else{reconstructed.update(target,op.target,op.length);patchSize+=9L+op.length;}
    }
    byte[] targetDigest=digest(target);
    if(!Arrays.equals(reconstructed.digest(),targetDigest))throw new IOException("reconstruction mismatch");
    if(patchSize*5>target.length*4L)throw new IOException("delta not worthwhile; use a full APK");
    try(DataOutputStream out=new DataOutputStream(new BufferedOutputStream(Files.newOutputStream(output,StandardOpenOption.CREATE_NEW)))){
      out.write(MAGIC);out.writeLong(base.length);out.writeLong(target.length);out.write(digest(base));out.write(targetDigest);out.writeInt(ops.size());
      for(Span op:ops){if(op.base>=0){out.writeByte(1);out.writeLong(op.base);out.writeLong(op.length);}else{out.writeByte(2);out.writeLong(op.length);out.write(target,op.target,op.length);}}
    }
    if(Files.size(output)!=patchSize)throw new IOException("patch length");
    System.out.println("PATCH_BYTES="+patchSize+" FULL_BYTES="+target.length+" OPS="+ops.size()+" SHA256="+HexFormat.of().formatHex(digest(Files.readAllBytes(output))));
  }
}
