/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Screen.FormCreate at 0x004e79c4.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Screen__FormCreate(int param_1)

{
  undefined *puVar1;
  undefined4 uVar2;
  int *piVar3;
  int iVar4;
  
  puVar1 = PTR_DAT_00552a08;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x304),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  *(undefined4 *)(param_1 + 0x340) = *(undefined4 *)(param_1 + 0x314);
  *(undefined4 *)(param_1 + 0x344) = *(undefined4 *)(param_1 + 0x318);
  *(undefined4 *)(param_1 + 0x34c) = 0;
  *(undefined1 *)(param_1 + 0x360) = 5;
  uVar2 = FUN_004a68e0(PTR_DAT_004a6888,1,param_1,0x14);
  *(undefined4 *)(param_1 + 0x35c) = uVar2;
  uVar2 = FUN_00403904(PTR_PTR_004e7534,1);
  *(undefined4 *)(param_1 + 0x354) = uVar2;
  iVar4 = 8;
  do {
    piVar3 = (int *)FUN_004bcac8(PTR_LAB_004bc828,1,param_1);
    (**(code **)(*piVar3 + 0x68))(piVar3,param_1);
    piVar3[0x9b] = param_1;
    piVar3[0x9a] = (int)&LAB_004e8310;
    if (*(char *)(*(int *)puVar1 + 0x355) != '\0') {
      piVar3[0x99] = *(int *)PTR_DAT_00552d54;
      piVar3[0x98] = (int)&LAB_004e7074;
    }
    FUN_0041e3dc(*(undefined4 *)(param_1 + 0x354),piVar3);
    iVar4 = iVar4 + -1;
  } while (iVar4 != 0);
  if (*(char *)(*(int *)puVar1 + 0x355) != '\0') {
    iVar4 = *(int *)(param_1 + 0x31c);
    *(undefined4 *)(iVar4 + 0x264) = *(undefined4 *)PTR_DAT_00552d54;
    *(undefined1 **)(iVar4 + 0x260) = &LAB_004e7074;
    *(undefined4 *)(iVar4 + 0x34c) = *(undefined4 *)PTR_DAT_00552d54;
    *(code **)(iVar4 + 0x348) = FUN_004e70ac;
  }
  *(undefined4 *)(param_1 + 0x350) = 0;
  *(undefined1 *)(param_1 + 0x358) = 0;
  return;
}

