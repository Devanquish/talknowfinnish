/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_ColoursHard.EtStateList1ClickEntry at 0x005106cc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_ColoursHard__EtStateList1ClickEntry(int param_1)

{
  undefined4 local_1c;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_18 = CONCAT31(local_18._1_3_,0xb);
  FUN_004e8498(param_1,"%s\\common\\sounds\\camera.wav",&local_1c,0);
  FUN_004e86ac(param_1);
  local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_14 = 0xb;
  local_10 = *(undefined4 *)(param_1 + 0x4ac);
  local_c = 0;
  FUN_004e1d50(*(undefined4 *)(param_1 + 0x3a0),0xd,"%s\\Colours\\Hard\\Cars\\Car%d.png",1,&local_18
              );
  return;
}

