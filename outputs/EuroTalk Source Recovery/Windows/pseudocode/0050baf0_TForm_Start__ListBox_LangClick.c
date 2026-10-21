/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Start.ListBox_LangClick at 0x0050baf0.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Start__ListBox_LangClick(int *param_1)

{
  int *piVar1;
  int iVar2;
  undefined4 uVar3;
  
  iVar2 = (**(code **)(*(int *)param_1[0xd8] + 0xcc))();
  if (-1 < iVar2) {
    piVar1 = (int *)param_1[0xd8];
    uVar3 = (**(code **)(*piVar1 + 0xcc))();
    piVar1 = (int *)piVar1[0x86];
    uVar3 = (**(code **)(*piVar1 + 0x18))(piVar1,uVar3);
    FUN_00548094(*(undefined4 *)PTR_DAT_00552a08,uVar3);
    if (*(char *)(*(int *)PTR_DAT_00552a08 + 0xcd0) != '\0') {
      FUN_00547f04(*(undefined4 *)PTR_DAT_00552a08,*(undefined4 *)(*(int *)PTR_DAT_00552a08 + 0x34c)
                  );
    }
    FUN_0050a4c4(param_1);
    (**(code **)(*param_1 + 0xfc))();
    (**(code **)(*(int *)param_1[0xca] + 100))
              ((int *)param_1[0xca],*(undefined1 *)(*(int *)PTR_DAT_00552a08 + 0xcbd));
  }
  return;
}

