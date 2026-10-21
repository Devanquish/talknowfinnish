/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Actor.DIBI_SliderMouseUp at 0x005099fc.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Actor__DIBI_SliderMouseUp(int param_1)

{
  undefined1 *puVar1;
  undefined4 *in_FS_OFFSET;
  undefined4 uStack_20;
  undefined1 *puStack_1c;
  undefined1 *puStack_18;
  undefined4 local_10;
  undefined1 local_c;
  undefined4 local_8;
  
  puStack_18 = &stack0xfffffffc;
  local_8 = 0;
  puStack_1c = &LAB_00509a75;
  uStack_20 = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_20;
  *(undefined1 *)(param_1 + 0x380) = 0;
  local_10 = *(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x330);
  local_c = 0xb;
  FUN_0040aeac("%s\\common\\sounds\\bing.wav",&local_10,0,&local_8);
  FUN_004be108(*(undefined4 *)(param_1 + 0x310),local_8);
  FUN_004bdabc(*(undefined4 *)(param_1 + 0x310));
  puVar1 = puStack_18;
  *in_FS_OFFSET = uStack_20;
  puStack_18 = &LAB_00509a7c;
  puStack_1c = (undefined1 *)0x509a74;
  FUN_0040473c(&local_8,uStack_20,puVar1);
  return;
}

