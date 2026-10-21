import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import java.nio.file.*;
import java.io.*;
public class ExportAllEuroTalk extends GhidraScript {
 public void run() throws Exception {
  Path out=Path.of(getScriptArgs()[0]);Files.createDirectories(out);
  DecompInterface d=new DecompInterface();d.openProgram(currentProgram);int ok=0,failed=0;
  try(PrintWriter code=new PrintWriter(Files.newBufferedWriter(out.resolve("all-functions.pseudo.c")));PrintWriter report=new PrintWriter(Files.newBufferedWriter(out.resolve("all-functions.tsv")))) {
   code.println("/* AUTOMATIC DECOMPILATION. Not original source, not buildable C.\n   Includes library/runtime code. Delphi types, register calling convention, exception handling and indirect calls require manual validation. */\n");
   report.println("address\tname\tstatus");
   FunctionIterator it=currentProgram.getFunctionManager().getFunctions(true);
   while(it.hasNext()&&!monitor.isCancelled()) {
    Function f=it.next();if(f.isExternal())continue;
    DecompileResults r=d.decompileFunction(f,10,monitor);
    if(r.decompileCompleted()&&r.getDecompiledFunction()!=null){code.println("\n/* ADDRESS "+f.getEntryPoint()+" : "+f.getName()+" */\n"+r.getDecompiledFunction().getC());report.println(f.getEntryPoint()+"\t"+f.getName()+"\tOK");ok++;}
    else{report.println(f.getEntryPoint()+"\t"+f.getName()+"\tFAILED "+r.getErrorMessage().replace('\n',' '));failed++;}
    if((ok+failed)%500==0){println("All functions: "+ok+" exported, "+failed+" failed");report.flush();code.flush();}
   }
  }finally{d.dispose();}
  println("ALL FUNCTIONS COMPLETE: "+ok+" exported, "+failed+" failed");
 }
}
