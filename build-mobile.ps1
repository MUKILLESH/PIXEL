# Run from the Godot project root. Build in isolation to leave desktop exports alone.
$ErrorActionPreference = 'Stop'
$editor = (Resolve-Path ./Godot_v4.7.2-stable_win64_console.exe).Path
$template = (Resolve-Path dist/web_nothreads_release.zip).Path.Replace('\','/')
$stage = New-Item -ItemType Directory -Path ("dist/mobile-" + [guid]::NewGuid())
$out = New-Item -ItemType Directory -Force ../Ashvale-Website/game
Copy-Item assets,scenes,scripts,data,project.godot,default_bus_layout.tres -Destination $stage -Recurse
$preset = (Get-Content export_presets.cfg -Raw -Encoding utf8).Split('[preset.2]',[StringSplitOptions]::None)[1]
$preset = "[preset.0]" + $preset.Replace('[preset.2.options]','[preset.0.options]').Replace('custom_template/release=""',('custom_template/release="' + $template + '"')).Replace('include_filter=""','include_filter="data/*.json"').Replace('vram_texture_compression/for_mobile=false','vram_texture_compression/for_mobile=true')
Set-Content "$stage/export_presets.cfg" $preset -Encoding utf8NoBOM
& $editor --headless --path $stage --import --log-file "$stage/import.log"
if ($LASTEXITCODE) { throw "Import failed" }
& $editor --headless --path $stage --export-release Web "$out/index.html" --log-file "$stage/export.log"
if ($LASTEXITCODE) { throw "Web export failed" }
