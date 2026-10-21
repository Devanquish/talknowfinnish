/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_CustomStart.FormCreate at 0x0052843c.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_CustomStart__FormCreate(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uVar2;
  undefined1 *puStack_28;
  undefined1 *puStack_24;
  undefined1 *puStack_20;
  undefined4 local_18;
  undefined1 local_14;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_20 = &stack0xfffffffc;
  local_8 = 0;
  puStack_24 = &LAB_005284e6;
  puStack_28 = (undefined1 *)*in_FS_OFFSET;
  *in_FS_OFFSET = &puStack_28;
  FUN_004e1ca4(*(undefined4 *)(param_1 + 0x2fc),*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x32c));
  FUN_00404a58(&local_8,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330),"\\start\\CustomStart.txt"
              );
  FUN_00528284(param_1,local_8);
  local_18 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_14 = 0xb;
  local_10 = *(undefined4 *)(param_1 + 0x300);
  local_c = 0xb;
  uVar2 = 1;
  FUN_004e1de0(*(undefined4 *)(param_1 + 0x2fc),"Background","%s\\start\\%s",1,&local_18);
  puVar1 = puStack_28;
  *in_FS_OFFSET = uVar2;
  puStack_28 = &LAB_005284ed;
  FUN_0040473c(&local_8,uVar2,puVar1);
  return;
}

