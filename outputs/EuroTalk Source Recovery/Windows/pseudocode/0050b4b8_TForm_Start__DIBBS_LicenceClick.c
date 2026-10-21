/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.DIBBS_LicenceClick at 0x0050b4b8.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__DIBBS_LicenceClick(int *param_1)

{
  int iVar1;
  undefined1 *puVar2;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar3;
  undefined1 *puStack_34;
  undefined1 *puStack_30;
  undefined1 *puStack_2c;
  undefined4 local_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined1 local_14 [16];
  
  puStack_2c = &stack0xfffffffc;
  local_20 = 0;
  puStack_30 = &LAB_0050b5d0;
  puStack_34 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_34;
  iVar1 = param_1[0xda];
  *(undefined4 *)(iVar1 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,local_14);
  FUN_004b21bc(iVar1,param_1,local_14);
  (**(code **)(*param_1 + 0x100))();
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_18 = 0xb;
  uVar3 = 0;
  FUN_004e1de0(param_1[0xbf],"Background","%s\\start\\Box.png",0,&local_1c);
  if (*(char *)((int)param_1 + 0x36d) != '\0') {
    FUN_004618a4(param_1[0xd5]);
  }
  FUN_004618a4(param_1[0xd4]);
  (**(code **)(*(int *)param_1[0xcc] + 0xe0))();
  local_1c = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c);
  local_18 = 0xb;
  FUN_0040aeac("%s\\..\\Licence.rtf",&local_1c,0,&local_20);
  (**(code **)(**(int **)(param_1[0xcc] + 0x248) + 0x68))(*(int **)(param_1[0xcc] + 0x248),local_20)
  ;
  FUN_004618a4(param_1[0xcc]);
  FUN_004618a4(param_1[0xcd]);
  FUN_004b26d8(param_1[0xda]);
  puVar2 = puStack_34;
  *in_FS_OFFSET = uVar3;
  puStack_34 = &LAB_0050b5d7;
  FUN_0040473c(&local_20,uVar3,puVar2);
  return;
}

