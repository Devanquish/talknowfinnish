/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.DIBBS_BoxExitClick at 0x0050b3cc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__DIBBS_BoxExitClick(int *param_1)

{
  int iVar1;
  undefined1 auStack_20 [16];
  undefined4 uStack_10;
  undefined1 uStack_c;
  
  iVar1 = param_1[0xda];
  *(undefined4 *)(iVar1 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,auStack_20);
  FUN_004b21bc(iVar1,param_1,auStack_20);
  uStack_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  uStack_c = 0xb;
  FUN_004e1de0(param_1[0xbf],"Background","%s\\start\\StartBG.png",0,&uStack_10);
  FUN_0046189c(param_1[0xd5]);
  FUN_0046189c(param_1[0xd4]);
  FUN_0046189c(param_1[0xcc]);
  FUN_0046189c(param_1[0xd1]);
  FUN_0046189c(param_1[0xce]);
  FUN_0046189c(param_1[0xcd]);
  (**(code **)(*param_1 + 0x104))();
  FUN_004b26d8(param_1[0xda]);
  return;
}

