library heidisql_dll;
{ HeidiSQL 的 DLL 版本：按 DET 的 Delphi 插件约定导出 db_ShowDllForm_Plugins。
  宿主 LoadLibrary 后调用导出函数取得 TMainForm 类并创建窗体，再把窗体嵌入自己的面板。 }

uses
  heidisql_dll_gdi in '..\..\source\heidisql_dll_gdi.pas',
  Vcl.Forms,
  System.SysUtils,
  Vcl.Dialogs,
  Vcl.Controls,
  Vcl.ComCtrls,
  Winapi.Windows,
  main in '..\..\source\main.pas' {MainForm},
  about in '..\..\source\about.pas' {AboutBox},
  connections in '..\..\source\connections.pas' {connform},
  loaddata in '..\..\source\loaddata.pas' {loaddataform},
  usermanager in '..\..\source\usermanager.pas' {UserManagerForm},
  rolemanagerpg in '..\..\source\rolemanagerpg.pas' {RoleManagerPgForm},
  rolemanagermssql in '..\..\source\rolemanagermssql.pas' {RoleManagerMssqlForm},
  preferences in '..\..\source\preferences.pas' {frmPreferences},
  tabletools in '..\..\source\tabletools.pas' {frmTableTools},
  printlist in '..\..\source\printlist.pas' {printlistForm},
  copytable in '..\..\source\copytable.pas' {CopyTableForm},
  insertfiles in '..\..\source\insertfiles.pas' {frmInsertFiles},
  apphelpers in '..\..\source\apphelpers.pas',
  sqlhelp in '..\..\source\sqlhelp.pas' {frmSQLhelp},
  dbstructures in '..\..\source\dbstructures.pas',
  dbstructures.mysql in '..\..\source\dbstructures.mysql.pas',
  dbstructures.mssql in '..\..\source\dbstructures.mssql.pas',
  dbstructures.postgresql in '..\..\source\dbstructures.postgresql.pas',
  dbstructures.sqlite in '..\..\source\dbstructures.sqlite.pas',
  dbstructures.interbase in '..\..\source\dbstructures.interbase.pas',
  column_selection in '..\..\source\column_selection.pas' {frmColumnSelection},
  data_sorting in '..\..\source\data_sorting.pas' {frmDataSorting},
  createdatabase in '..\..\source\createdatabase.pas' {CreateDatabaseForm},
  updatecheck in '..\..\source\updatecheck.pas' {frmUpdateCheck},
  editvar in '..\..\source\editvar.pas' {frmEditVariable},
  view in '..\..\source\view.pas' {frmView},
  selectdbobject in '..\..\source\selectdbobject.pas' {frmSelectDBObject},
  texteditor in '..\..\source\texteditor.pas' {frmTextEditor},
  grideditlinks in '..\..\source\grideditlinks.pas',
  routine_editor in '..\..\source\routine_editor.pas' {frmRoutineEditor},
  table_editor in '..\..\source\table_editor.pas' {frmTableEditor},
  dbconnection in '..\..\source\dbconnection.pas',
  trigger_editor in '..\..\source\trigger_editor.pas' {frmTriggerEditor: TFrame},
  searchreplace in '..\..\source\searchreplace.pas' {frmSearchReplace},
  event_editor in '..\..\source\event_editor.pas' {frmEventEditor: TFrame},
  loginform in '..\..\source\loginform.pas' {frmLogin},
  Cromis.DirectoryWatch in '..\..\source\Cromis.DirectoryWatch.pas',
  exportgrid in '..\..\source\exportgrid.pas' {frmExportGrid},
  syncdb in '..\..\source\syncdb.pas' {frmSyncDB},
  gnugettext in '..\..\source\gnugettext.pas',
  JumpList in '..\..\source\JumpList.pas',
  extra_controls in '..\..\source\extra_controls.pas',
  change_password in '..\..\source\change_password.pas' {frmPasswordChange},
  Vcl.Themes,
  Vcl.Styles,
  Vcl.Graphics,
  theme_preview in '..\..\source\theme_preview.pas' {frmThemePreview},
  csv_detector in '..\..\source\csv_detector.pas' {frmCsvDetector},
  generic_types in '..\..\source\generic_types.pas',
  customize_highlighter in '..\..\source\customize_highlighter.pas' {frmCustomizeHighlighter},
  Xml.VerySimple in '..\..\source\Xml.VerySimple.pas',
  Sequal.Suggest in '..\..\source\Sequal.Suggest.pas' {SequalSuggestForm},
  reformatter in '..\..\source\reformatter.pas' {frmReformatter},
  heidisql_dll_init in '..\..\source\heidisql_dll_init.pas';

{$R ..\..\res\icon.RES}
{$R ..\..\res\icon-question.RES}
{$R ..\..\res\version.RES}
{$IFDEF CPUX64}{$R ..\..\res\updater.RES}{$ENDIF}
{$R ..\..\res\styles.RES}

type
  TLangStyle = (lsDelphi, lsVCDLG, lsVCMFC, lsQT, lsEXE);

var
  GModuleName: AnsiString;

procedure db_ShowDllForm_Plugins(var ls: TLangStyle; var frm: TFormClass; var strModuleName: PAnsiChar); stdcall;
begin
  ls := lsDelphi;
  frm := TMainForm;
  GModuleName := AnsiString('HeidiSQL');
  strModuleName := PAnsiChar(GModuleName);
end;

exports
  db_ShowDllForm_Plugins;

begin
  InitHeidiSQLDllApp;
end.
