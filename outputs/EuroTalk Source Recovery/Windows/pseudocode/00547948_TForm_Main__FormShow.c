/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Main.FormShow at 0x00547948.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Main__FormShow(int param_1)

{
  undefined1 *puVar1;
  char cVar2;
  undefined4 uVar3;
  HWND pHVar4;
  undefined4 *in_FS_OFFSET;
  UINT UVar5;
  WPARAM WVar6;
  LPARAM LVar7;
  undefined4 uStack_1c;
  undefined1 *puStack_18;
  undefined1 *puStack_14;
  undefined4 local_8;
  
  puStack_14 = &stack0xfffffffc;
  local_8 = 0;
  puStack_18 = &LAB_00547a84;
  uStack_1c = *in_FS_OFFSET;
  *in_FS_OFFSET = &uStack_1c;
  cVar2 = FUN_00543b4c(param_1);
  if (cVar2 == '\0') {
    FUN_0047e094(param_1);
  }
  else {
    if (*(char *)(param_1 + 0x35c) == '\0') {
      FUN_00404a58(&local_8,*(undefined4 *)(param_1 + 0x330),"\\start\\CustomStart.txt");
      cVar2 = FUN_0040a2c8(local_8);
      if (cVar2 == '\0') {
        uVar3 = FUN_00545528(param_1);
        FUN_00545494(param_1,uVar3,0);
        LVar7 = 0;
        WVar6 = 0;
        UVar5 = 0x8000;
        pHVar4 = (HWND)FUN_00467c14(uVar3);
        PostMessageA(pHVar4,UVar5,WVar6,LVar7);
      }
      else {
        uVar3 = FUN_004ba2e4(*(undefined4 *)(param_1 + 0x2f8),PTR_LAB_00527fb8);
        *(undefined4 *)PTR_DAT_00552dcc = uVar3;
        FUN_00545494(param_1,*(undefined4 *)PTR_DAT_00552dcc,0);
        LVar7 = 0;
        WVar6 = 0;
        UVar5 = 0x8000;
        pHVar4 = (HWND)FUN_00467c14(*(undefined4 *)PTR_DAT_00552dcc);
        PostMessageA(pHVar4,UVar5,WVar6,LVar7);
      }
    }
    else {
      uVar3 = FUN_004ba2e4(*(undefined4 *)(param_1 + 0x2f8),PTR_LAB_0050d194);
      *(undefined4 *)PTR_DAT_00552f4c = uVar3;
      FUN_00545494(param_1,*(undefined4 *)PTR_DAT_00552f4c,0);
      LVar7 = 0;
      WVar6 = 0;
      UVar5 = 0x8000;
      pHVar4 = (HWND)FUN_00467c14(*(undefined4 *)PTR_DAT_00552f4c);
      PostMessageA(pHVar4,UVar5,WVar6,LVar7);
    }
    if (*(char *)(param_1 + 0x355) != '\0') {
      FUN_004e677c(*(undefined4 *)PTR_DAT_00552d54);
    }
  }
  puVar1 = puStack_14;
  *in_FS_OFFSET = uStack_1c;
  puStack_14 = &LAB_00547a8b;
  puStack_18 = (undefined1 *)0x547a83;
  FUN_0040473c(&local_8,uStack_1c,puVar1);
  return;
}

