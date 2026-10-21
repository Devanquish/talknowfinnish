/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_StartNew.DIBBS_iPodClick at 0x00542344.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_StartNew__DIBBS_iPodClick(int *param_1)

{
  undefined4 uVar1;
  HWND hWnd;
  int iVar2;
  tagRECT *lpRect;
  tagRECT tStack_28;
  undefined1 local_18 [16];
  
  iVar2 = param_1[0xda];
  *(undefined4 *)(iVar2 + 0x78) = 500;
  lpRect = &tStack_28;
  (**(code **)(*param_1 + 0x44))(param_1,local_18);
  FUN_004b21bc(iVar2,param_1,local_18);
  FUN_0046189c(param_1[0xd8]);
  FUN_004618a4(param_1[0xe0]);
  FUN_004b26d8(param_1[0xda]);
  if (*(int *)PTR_DAT_00552fa0 == 0) {
    uVar1 = FUN_00479ecc(PTR_LAB_0053f18c,1,*(undefined4 *)PTR_DAT_00552da0);
    *(undefined4 *)PTR_DAT_00552fa0 = uVar1;
  }
  hWnd = (HWND)FUN_00467c14(*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x2f8));
  GetWindowRect(hWnd,lpRect);
  FUN_00460ad4(*(undefined4 *)PTR_DAT_00552fa0,tStack_28.left + 0x11a);
  FUN_00460af8(*(undefined4 *)PTR_DAT_00552fa0,tStack_28.top + 0x202);
  (**(code **)(**(int **)PTR_DAT_00552fa0 + 0xec))();
  iVar2 = param_1[0xda];
  *(undefined4 *)(iVar2 + 0x78) = 500;
  (**(code **)(*param_1 + 0x44))(param_1,local_18);
  FUN_004b21bc(iVar2,param_1,local_18);
  FUN_0046189c(param_1[0xe0]);
  if (*(int *)(*(int *)PTR_DAT_00552a08 + 0x360) == 0) {
    iVar2 = (**(code **)(**(int **)(*(int *)PTR_DAT_00552a08 + 0x37c) + 0x14))();
    if (1 < iVar2) {
      FUN_004618a4(param_1[0xd8]);
    }
  }
  FUN_004b26d8(param_1[0xda]);
  return;
}

