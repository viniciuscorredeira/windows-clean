# CadaUsuario-Extra.ps1 - roda no primeiro logon de CADA conta (UserOnce), no contexto do proprio usuario (revisao 6, 10/12/2026).
# Chaves de HKCU\Software\Classes ficam no UsrClass.dat, que nao existe no perfil padrao: por isso vao aqui.
Set-Culture -CultureInfo 'pt-BR';
# Explorador sem "Galeria" na lateral (revisao 5)
reg.exe add 'HKCU\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}' /v System.IsPinnedToNameSpaceTree /t REG_DWORD /d 0 /f;
# Explorador nao adivinha o tipo de pasta (musica, fotos...): pastas grandes abrem mais rapido (revisao 6)
reg.exe add 'HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell' /v FolderType /t REG_SZ /d NotSpecified /f;
