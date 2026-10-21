/* DECOMPILED PSEUDOCODE, NOT ORIGINAL SOURCE.
   Delphi method: TForm_Main.FormCreate at 0x00547320.
   Types, prototypes and exception handling require verification. */


/* Recovered Delphi RTTI method name; types and calling convention need manual verification. */

void TForm_Main__FormCreate(int param_1)

{
  undefined1 *puVar1;
  HANDLE hObject;
  DWORD DVar2;
  int iVar3;
  int iVar4;
  undefined4 uVar5;
  undefined2 extraout_var;
  undefined2 extraout_var_00;
  undefined2 extraout_var_01;
  undefined2 extraout_var_02;
  undefined2 extraout_var_03;
  undefined2 extraout_var_04;
  undefined2 extraout_var_05;
  undefined2 extraout_var_06;
  undefined2 extraout_var_07;
  undefined2 extraout_var_08;
  undefined2 extraout_var_09;
  undefined2 extraout_var_10;
  undefined2 uVar6;
  undefined2 extraout_var_11;
  undefined2 extraout_var_12;
  undefined4 unaff_EBX;
  undefined4 unaff_ESI;
  undefined4 unaff_EDI;
  int iVar7;
  undefined4 *in_FS_OFFSET;
  undefined4 local_40;
  uint local_3c;
  undefined4 uVar8;
  undefined4 local_28;
  undefined1 *local_24;
  undefined1 *local_20;
  int local_10;
  undefined4 local_c;
  undefined4 local_8;
  
  local_20 = &stack0xfffffffc;
  local_10 = 7;
  do {
    local_8 = 0;
    local_10 = local_10 + -1;
  } while (local_10 != 0);
  local_24 = &LAB_00547761;
  local_28 = *in_FS_OFFSET;
  *in_FS_OFFSET = &local_28;
  uVar8 = 1;
  local_3c = 0x547353;
  hObject = CreateSemaphoreA((LPSECURITY_ATTRIBUTES)0x0,0,1,"CAPTAINS MAGIC TALKNOWPLUS SEMAPHORE");
  if (hObject != (HANDLE)0x0) {
    DVar2 = GetLastError();
    if (DVar2 == 0xb7) {
      CloseHandle(hObject);
      FUN_004395e0("TalkNow is already running",2,CONCAT22(extraout_var,DAT_00547798));
                    /* WARNING: Subroutine does not return */
      FUN_00404624();
    }
  }
  iVar3 = FUN_00402ee8();
  uVar6 = extraout_var_00;
  if (0 < iVar3) {
    iVar7 = 1;
    do {
      FUN_00402f50(iVar7,&local_c);
      FUN_004de064(&local_c,&DAT_005477c8,&stack0xffffffec);
      FUN_00409724(unaff_EBX,&local_10);
      iVar4 = FUN_004093fc(local_10,"force");
      if (iVar4 == 0) {
        *(undefined1 *)(param_1 + 0x30d) = 1;
        uVar6 = extraout_var_01;
      }
      else {
        iVar4 = FUN_004093fc(local_10,&DAT_005477e4);
        if (iVar4 == 0) {
          *(undefined1 *)(param_1 + 0x35c) = 1;
          uVar6 = extraout_var_02;
        }
        else {
          iVar4 = FUN_004093fc(local_10,"remote");
          if (iVar4 == 0) {
            *(undefined1 *)(param_1 + 0x355) = 1;
            FUN_00409724(local_c,&stack0xffffffe8);
            uVar5 = FUN_00409efc(unaff_ESI);
            *(undefined4 *)(param_1 + 0x358) = uVar5;
            uVar6 = extraout_var_03;
          }
          else {
            iVar4 = FUN_004093fc(local_10,&DAT_00547804);
            if (iVar4 == 0) {
              *(undefined1 *)(param_1 + 0x35e) = 1;
              FUN_00409724(local_c,&stack0xffffffe4);
              uVar5 = FUN_00409efc(unaff_EDI);
              *(undefined4 *)(param_1 + 0x360) = uVar5;
              uVar6 = extraout_var_04;
            }
            else {
              iVar4 = FUN_004093fc(local_10,"target");
              if (iVar4 == 0) {
                FUN_00409724(local_c,&local_20);
                uVar5 = FUN_00409efc(local_20);
                *(undefined4 *)(param_1 + 0x360) = uVar5;
                uVar6 = extraout_var_05;
              }
              else {
                iVar4 = FUN_004093fc(local_10,"timeout");
                if (iVar4 == 0) {
                  FUN_00409724(local_c,&local_24);
                  uVar5 = FUN_00409efc(local_24);
                  *(undefined4 *)(param_1 + 0x364) = uVar5;
                  uVar6 = extraout_var_06;
                }
                else {
                  iVar4 = FUN_004093fc(local_10,"install");
                  if (iVar4 == 0) {
                    *(undefined1 *)(param_1 + 0x300) = 1;
                    FUN_00409724(local_c,&local_28);
                    iVar4 = FUN_00404a0c(local_28);
                    if (iVar4 == 0) {
                      FUN_00404790(param_1 + 0x304,"EuroTalk\\TalkNowPlus");
                      uVar6 = extraout_var_07;
                    }
                    else {
                      uVar5 = 0x54750e;
                      FUN_00409724(local_c,&stack0xffffffd4);
                      FUN_00404790(param_1 + 0x304,uVar5);
                      uVar6 = extraout_var_08;
                    }
                  }
                  else {
                    iVar4 = FUN_004093fc(local_10,"source");
                    uVar6 = extraout_var_09;
                    if (iVar4 == 0) {
                      FUN_00409724(local_c,&stack0xffffffd0);
                      uVar5 = FUN_00409f38(uVar8,0);
                      *(undefined4 *)(param_1 + 0x308) = uVar5;
                      uVar6 = extraout_var_10;
                    }
                  }
                }
              }
            }
          }
        }
      }
      iVar7 = iVar7 + 1;
      iVar3 = iVar3 + -1;
    } while (iVar3 != 0);
  }
  if ((*(int *)PTR_DAT_00553024 == 2) && (*(int *)PTR_DAT_00552b28 < 5)) {
    FUN_004395e0("This program is not recommended for use on NT4",0,CONCAT22(uVar6,DAT_00547798));
  }
  if (*(char *)(param_1 + 0x30d) == '\0') {
    iVar3 = FUN_0047f298(*(undefined4 *)PTR_DAT_00553000);
    if (0x3ff < iVar3) {
      iVar3 = FUN_0047f28c(*(undefined4 *)PTR_DAT_00553000);
      if (0x2ff < iVar3) goto LAB_005475ee;
    }
    local_40 = 0x400;
    local_3c = local_3c & 0xffffff00;
    FUN_0040aeac("Talk Now requires a screen resolution at least %d x %d.  Please increase your screen resolution and try again."
                 ,&local_40,1);
    FUN_004395e0(local_8,1,CONCAT22(extraout_var_11,DAT_00547798));
                    /* WARNING: Subroutine does not return */
    FUN_00404624();
  }
LAB_005475ee:
  FUN_0047acc0(param_1,0x400);
  FUN_0047acf0(param_1,0x300);
  if (*(char *)(param_1 + 0x30d) != '\0') {
    iVar3 = FUN_00543878(0x400,0x300);
    *(char *)(param_1 + 0x30d) = '\x01' - (iVar3 == 0);
    if (*(char *)(param_1 + 0x30d) == '\0') {
      FUN_004395e0("Couldn\'t set required screen-res",2,CONCAT22(extraout_var_12,DAT_00547798));
    }
    else {
      FUN_0047b6a0(param_1,0);
      FUN_00460b20(param_1,0x400);
      FUN_00460b44(param_1,0x300);
      FUN_00460af8(param_1,0);
      FUN_00460ad4(param_1,0);
      FUN_00460ad4(*(undefined4 *)(param_1 + 0x2f8),0);
      FUN_00460af8(*(undefined4 *)(param_1 + 0x2f8),0);
    }
  }
  if (*(char *)(param_1 + 0x30d) == '\0') {
    iVar3 = FUN_0047f298(*(undefined4 *)PTR_DAT_00553000);
    if (iVar3 < 0x401) {
      FUN_0047b6a0(param_1,0);
      FUN_00460b20(param_1,0x400);
      FUN_00460b44(param_1,0x300);
      FUN_00460af8(param_1,0);
      FUN_00460ad4(param_1,0);
    }
  }
  uVar8 = FUN_00403904(PTR_PTR_0041c318,1);
  *(undefined4 *)(param_1 + 0x37c) = uVar8;
  uVar8 = FUN_00403904(PTR_PTR_0041c318,1);
  *(undefined4 *)(param_1 + 0x380) = uVar8;
  uVar8 = FUN_00403904(PTR_PTR_0041c318,1);
  *(undefined4 *)(param_1 + 900) = uVar8;
  uVar8 = FUN_00403904(PTR_PTR_004c0520,1);
  puVar1 = local_20;
  *(undefined4 *)(param_1 + 0x4c8) = uVar8;
  *(undefined4 *)(param_1 + 0x350) = 0xffffffff;
  *(undefined4 *)(param_1 + 0x34c) = 0xffffffff;
  *in_FS_OFFSET = local_28;
  local_20 = &LAB_00547768;
  local_24 = (undefined1 *)0x547760;
  FUN_00404760(&stack0xffffffd0,0xb,puVar1);
  return;
}

