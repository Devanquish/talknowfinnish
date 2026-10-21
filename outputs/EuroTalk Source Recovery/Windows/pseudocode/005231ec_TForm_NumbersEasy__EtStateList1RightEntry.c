/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_NumbersEasy.EtStateList1RightEntry at 0x005231ec.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_NumbersEasy__EtStateList1RightEntry(int *param_1)

{
  int iVar1;
  int iVar2;
  
  if (*(char *)((int)param_1 + 0x529) == '\0') {
    FUN_005493c8(*(undefined4 *)PTR_DAT_00552a08,5,param_1[0x146]);
    *(undefined1 *)((int)param_1 + 0x529) = 1;
  }
  (**(code **)(*(int *)param_1[0xc3] + 100))((int *)param_1[0xc3],0);
  param_1[0x149] = 0;
  iVar2 = 1;
  do {
    iVar1 = FUN_004de8fc(10);
    FUN_0052299c(param_1,param_1[(param_1[0xe1] - iVar2) + 0x10f],param_1[param_1[0x147] + 0xf7],
                 (iVar2 + -1) * 6,iVar1 + -5);
    FUN_004615c4(param_1[(param_1[0xe1] - iVar2) + 0x10f]);
    FUN_004618a4(param_1[(param_1[0xe1] - iVar2) + 0x10f]);
    (**(code **)(*param_1 + 0x88))();
    iVar2 = iVar2 + 1;
  } while (iVar2 != 6);
  FUN_004de83c(param_1[0xdf],param_1[param_1[0x147] + 0xf7]);
  FUN_004615c4(param_1[0xdf]);
  FUN_004618a4(param_1[0xdf]);
  FUN_00403b3c(param_1,2);
  return;
}

