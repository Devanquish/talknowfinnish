import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.SourceType;
import java.nio.file.*;
public class ImportEuroTalk extends GhidraScript {
 public void run() throws Exception {
  int count=0;
  for(String line:Files.readAllLines(Path.of(getScriptArgs()[0]))) {
   if(line.startsWith("address"))continue;
   String[] cols=line.split("\t",-1);Address a=toAddr(Long.parseLong(cols[0].substring(2),16));
   String name=(cols[1]+"__"+cols[2]).replaceAll("[^A-Za-z0-9_]","_");
   disassemble(a);Function f=getFunctionAt(a);if(f==null)f=createFunction(a,name);
   if(f!=null){f.setName(name,SourceType.USER_DEFINED);f.setComment("Recovered Delphi RTTI method name; types and calling convention need manual verification.");count++;}
  }
  println("Imported Delphi methods: "+count);
 }
}
