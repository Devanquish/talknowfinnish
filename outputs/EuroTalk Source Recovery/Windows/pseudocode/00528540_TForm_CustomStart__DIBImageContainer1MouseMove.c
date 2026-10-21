/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CustomStart.DIBImageContainer1MouseMove at 0x00528540.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CustomStart__DIBImageContainer1MouseMove
               (int param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,
               undefined4 param_5)

{
  BOOL BVar1;
  undefined2 extraout_var;
  undefined2 extraout_var_00;
  undefined2 uVar2;
  
  *(undefined4 *)(param_1 + 0x328) = param_5;
  *(undefined4 *)(param_1 + 0x32c) = param_4;
  BVar1 = PtInRect((RECT *)(param_1 + 0x304),*(POINT *)(param_1 + 0x328));
  uVar2 = extraout_var;
  if ((BVar1 == 0) &&
     (BVar1 = PtInRect((RECT *)(param_1 + 0x314),*(POINT *)(param_1 + 0x328)),
     uVar2 = extraout_var_00, BVar1 == 0)) {
    FUN_0047f7e8(*(undefined4 *)PTR_DAT_00553000,0);
    return;
  }
  FUN_0047f7e8(*(undefined4 *)PTR_DAT_00553000,CONCAT22(uVar2,0xffeb));
  return;
}

