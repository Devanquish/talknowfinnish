/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.SectClick at 0x0050e4e0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__SectClick(int *param_1,undefined4 param_2)

{
  int iVar1;
  undefined3 uVar2;
  
  FUN_004a6a18(param_1[0x107],0);
  iVar1 = FUN_00403af0(param_2,PTR_PTR_004a57b0);
  FUN_004a6520(iVar1,9);
  (**(code **)(*param_1 + 0x88))();
  uVar2 = (undefined3)((uint)*(undefined4 *)(iVar1 + 0xc) >> 8);
  switch(*(undefined4 *)(iVar1 + 0xc)) {
  case 1:
    FUN_00542934(CONCAT31(uVar2,0xe),1);
    return;
  case 2:
    FUN_00542934(CONCAT31(uVar2,0x14),1);
    return;
  case 3:
    FUN_00542934(CONCAT31(uVar2,0x19),1);
    return;
  case 4:
    FUN_00542934(CONCAT31(uVar2,0x1e),1);
    return;
  case 5:
    FUN_00542934(CONCAT31(uVar2,0x23),1);
    return;
  case 6:
    FUN_00542934(CONCAT31(uVar2,0x28),1);
    return;
  case 7:
    FUN_00542934(CONCAT31(uVar2,0x2d),1);
    return;
  case 8:
    FUN_00542934(CONCAT31(uVar2,0x32),1);
    return;
  case 9:
    FUN_00542934(CONCAT31(uVar2,0x37),1);
    return;
  case 10:
    FUN_00542934(CONCAT31(uVar2,0x3c),1);
  }
  return;
}

