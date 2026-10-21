/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_WordsHard.EtStateList1SayWordEntry at 0x004ff438.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_WordsHard__EtStateList1SayWordEntry(int param_1)

{
  int iVar1;
  undefined4 uStack_2c;
  undefined1 *puStack_28;
  undefined4 uStack_24;
  undefined1 uStack_20;
  undefined4 uStack_1c;
  undefined1 uStack_18;
  undefined4 uStack_14;
  undefined1 uStack_10;
  undefined4 uStack_c;
  undefined1 uStack_8;
  
  if (*(char *)(param_1 + 0x469) == '\0') {
    *(undefined4 *)(param_1 + 0x44c) =
         *(undefined4 *)(param_1 + 0x404 + *(int *)(param_1 + 0x43c) * 4);
    puStack_28 = (undefined1 *)0x4ff47d;
    (**(code **)(**(int **)(param_1 + 0x30c) + 100))(*(int **)(param_1 + 0x30c),1);
    uStack_24 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x340);
    uStack_20 = 0xb;
    uStack_1c = *(undefined4 *)(param_1 + 0x454);
    uStack_18 = 0xb;
    uStack_14 = *(undefined4 *)(param_1 + 0x454);
    uStack_10 = 0xb;
    uStack_c = *(undefined4 *)(param_1 + 0x44c);
    uStack_8 = 0;
    uStack_2c = 3;
    puStack_28 = (undefined1 *)&uStack_24;
    FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),"Target","%s\\%s\\%s%d.PNG");
    FUN_004618a4(*(undefined4 *)(param_1 + 0x3a8));
    if (*(char *)(*(int *)(param_1 + 0x3ac) + 0x57) != '\0') {
      uStack_2c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x338);
      puStack_28 = (undefined1 *)CONCAT31(puStack_28._1_3_,0xb);
      uStack_24 = *(undefined4 *)(param_1 + 0x454);
      uStack_20 = 0xb;
      uStack_1c = *(undefined4 *)(param_1 + 0x454);
      uStack_18 = 0xb;
      uStack_14 = *(undefined4 *)(param_1 + 0x44c);
      uStack_10 = 0;
      FUN_004e1de0(*(undefined4 *)(param_1 + 0x3a0),&DAT_004ff610,"%s\\TLIT\\%s\\%s%d.PNG",3,
                   &uStack_2c);
      FUN_004618a4(*(undefined4 *)(param_1 + 0x3b0));
    }
    FUN_004e7b08(param_1,*(undefined4 *)(param_1 + 0x454),*(undefined4 *)(param_1 + 0x44c),3);
    if (*(char *)(param_1 + 0x465) != '\0') {
      FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_004ff618);
      iVar1 = FUN_004032c0(*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0xcdc));
      FUN_0043c704(*(undefined4 *)(param_1 + 0x3dc),
                   iVar1 + *(int *)(*(int *)PTR_DAT_00552a08 + 0xcd8));
      FUN_0043c6f4(*(undefined4 *)(param_1 + 0x3dc),1);
    }
  }
  else {
    puStack_28 = (undefined1 *)0x4ff458;
    FUN_004f996c(*(undefined4 *)(param_1 + 0x3a4),DAT_004ff5c0);
  }
  return;
}

