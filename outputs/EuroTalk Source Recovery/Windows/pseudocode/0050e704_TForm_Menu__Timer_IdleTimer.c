/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Menu.Timer_IdleTimer at 0x0050e704.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Menu__Timer_IdleTimer(int param_1)

{
  char cVar1;
  int iVar2;
  
  *(undefined1 *)(param_1 + 0x4fc) = 1;
  if (*(char *)(param_1 + 0x4fd) == '\0') {
    iVar2 = 1;
    do {
      cVar1 = (**(code **)(**(int **)(param_1 + 0x41c + iVar2 * 4) + 0x50))();
      if (cVar1 != '\0') {
        FUN_004a6bd4(*(undefined4 *)(param_1 + 0x41c),500,
                     *(undefined4 *)(param_1 + 0x41c + iVar2 * 4),DAT_0050e7d0,8,0);
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 != 0xb);
    FUN_0043c704(*(undefined4 *)(param_1 + 0x334),1000);
  }
  else {
    iVar2 = 1;
    do {
      cVar1 = (**(code **)(**(int **)(param_1 + 0x41c + iVar2 * 4) + 0x50))();
      if (cVar1 != '\0') {
        FUN_004a6bd4(*(undefined4 *)(param_1 + 0x41c),500,
                     *(undefined4 *)(param_1 + 0x41c + iVar2 * 4),DAT_0050e7d0,0,8);
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 != 0xb);
    iVar2 = FUN_004de8fc(5000);
    FUN_0043c704(*(undefined4 *)(param_1 + 0x334),iVar2 + 1000);
  }
  *(byte *)(param_1 + 0x4fd) = *(byte *)(param_1 + 0x4fd) ^ 1;
  return;
}

