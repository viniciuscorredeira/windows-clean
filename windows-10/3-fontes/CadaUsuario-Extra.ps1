# CadaUsuario-Extra.ps1 - roda no primeiro logon de CADA conta (UserOnce), no contexto do proprio usuario (Windows 10 Pro 22H2; base: Windows 11 revisao 7).
# Chaves de HKCU\Software\Classes ficam no UsrClass.dat, que nao existe no perfil padrao: por isso vao aqui.
Set-Culture -CultureInfo 'pt-BR';
# Explorador nao adivinha o tipo de pasta (musica, fotos...): pastas grandes abrem mais rapido
reg.exe add 'HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell' /v FolderType /t REG_SZ /d NotSpecified /f;
