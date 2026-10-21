import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import java.nio.file.*;
import java.io.*;
import java.util.*;
public class ExportEuroTalk extends GhidraScript {
 public void run() throws Exception {
  String[] args=getScriptArgs();Path out=Path.of(args[1]);Files.createDirectories(out);
  DecompInterface decompiler=new DecompInterface();decompiler.openProgram(currentProgram);
  int count=0,failed=0;Set<Long> seen=new HashSet<>();
  try(PrintWriter report=new PrintWriter(Files.newBufferedWriter(out.resolve("decompilation.tsv")))) {
   report.println("address\tmethod\tstatus");
   for(String line:Files.readAllLines(Path.of(args[0]))) {
    if(line.startsWith("address"))continue;String[] cols=line.split("\t",-1);
    long value=Long.parseLong(cols[0].substring(2),16);if(!seen.add(value))continue;
    Function f=getFunctionAt(toAddr(value));
    if(f==null){report.println(cols[0]+"\t"+cols[2]+"\tNO_FUNCTION");failed++;continue;}
    DecompileResults result=decompiler.decompileFunction(f,20,monitor);
    if(result.decompileCompleted() && result.getDecompiledFunction()!=null) {
     String name=cols[0].substring(2)+"_"+f.getName()+".c";
     Files.writeString(out.resolve(name),"/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.\n   Delphi method: "+cols[1]+"."+cols[2]+" at "+cols[0]+".\n   Types, prototypes and exception handling require verification. */\n\n"+result.getDecompiledFunction().getC());count++;
     report.println(cols[0]+"\t"+f.getName()+"\tOK");
    }else{report.println(cols[0]+"\t"+f.getName()+"\tFAILED: "+result.getErrorMessage().replace('\n',' '));failed++;}
    if((count+failed)%100==0){println("Decompiled "+count+", failed "+failed);report.flush();}
   }
  } finally {decompiler.dispose();}
  println("DECOMPILATION COMPLETE: "+count+" exported, "+failed+" failed");
 }
}
