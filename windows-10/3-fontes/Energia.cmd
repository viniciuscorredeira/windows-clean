powercfg.exe /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 45e11d98-6d30-4c10-9164-24327a60a3a6
powercfg.exe /setactive 45e11d98-6d30-4c10-9164-24327a60a3a6
powercfg.exe /hibernate off
powercfg.exe /change monitor-timeout-ac 10
powercfg.exe /change monitor-timeout-dc 10
powercfg.exe /change standby-timeout-ac 0
powercfg.exe /change standby-timeout-dc 0
powercfg.exe /setacvalueindex SCHEME_CURRENT SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setacvalueindex SCHEME_CURRENT SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setacvalueindex SCHEME_BALANCED SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setdcvalueindex SCHEME_BALANCED SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setacvalueindex SCHEME_BALANCED SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setdcvalueindex SCHEME_BALANCED SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setacvalueindex SCHEME_MIN SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setdcvalueindex SCHEME_MIN SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setacvalueindex SCHEME_MIN SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setdcvalueindex SCHEME_MIN SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setacvalueindex SCHEME_MAX SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setdcvalueindex SCHEME_MAX SUB_BUTTONS 7648efa3-dd9c-4e3e-b566-50f929386280 3
powercfg.exe /setacvalueindex SCHEME_MAX SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setdcvalueindex SCHEME_MAX SUB_BUTTONS 96996bc0-ad50-47ec-923b-6f41874dd9eb 0
powercfg.exe /setacvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg.exe /setdcvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg.exe /setacvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 0
powercfg.exe /setdcvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 0
powercfg.exe /setacvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0
powercfg.exe /setdcvalueindex 45e11d98-6d30-4c10-9164-24327a60a3a6 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0
powercfg.exe /setactive 45e11d98-6d30-4c10-9164-24327a60a3a6
reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" /v ShowSleepOption /t REG_DWORD /d 0 /f
reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings" /v ShowLockOption /t REG_DWORD /d 0 /f
