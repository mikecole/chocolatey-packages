# Where each plugin from the release goes: item name in the zip => destination folder
function Get-MasterMeTargets {
  $commonFiles = [Environment]::GetFolderPath('CommonProgramFiles')
  $programFiles = [Environment]::GetFolderPath('ProgramFiles')
  [ordered]@{
    'master_me.vst3'              = Join-Path $commonFiles 'VST3'
    'master_me.clap'              = Join-Path $commonFiles 'CLAP'
    'master_me.lv2'               = Join-Path $commonFiles 'LV2'
    'master_me-easy-presets.lv2'  = Join-Path $commonFiles 'LV2'
    'master_me-vst.dll'           = Join-Path $programFiles 'VSTPlugins'
  }
}
