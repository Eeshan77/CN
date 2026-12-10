$ErrorActionPreference = 'Stop'
$root = Join-Path ([Environment]::GetFolderPath('Desktop')) ('CN-Prepared-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $root | Out-Null
$zip = Join-Path $root 'source.zip'
Invoke-WebRequest -UseBasicParsing -Uri 'https://codeload.github.com/Parag1337/cn/zip/refs/heads/main' -OutFile $zip
Expand-Archive -LiteralPath $zip -DestinationPath $root
$src = Join-Path $root 'cn-main'
$dest = Join-Path $root 'CN'
New-Item -ItemType Directory -Path $dest | Out-Null
$names = [ordered]@{
'Assingment_1'='Unipolar-Polar-NRZ-NRZI-Bipolar-Manchester-Differential-Manchester-Encoding'
'Assingment_2'='Networking-Commands-and-Router-Configuration'
'Assingment_4_Hamming'='Hamming-Code'
'Assingment_3_crc'='CRC-Error-Detection'
'Assingment_5_arq'='One-Bit-ARQ'
'Assingment_6_gbn'='Go-Back-N'
'Assingment_7_sr'='Selective-Repeat'
'Assingment_8_ospf'='OSPF-Routing'
'Assingment_9_rip'='RIP-Routing'
'Assingment_10_fileandHello'='TCP-Hello-and-File-Transfer'
'Assingment_11_cal'='TCP-Arithmetic-and-Trigonometric-Calculator'
'Assingment_12_tcp'='TCP-Audio-and-Video-Transfer'
'Assingment_13_udp'='UDP-File-Transfer'
'Assingment_15_subnetting'='Subnetting-and-IP-Addressing'
'Assingment_16_dns'='DNS-Lookup'
'Assingment_17_packet_ana'='Ethernet-IP-TCP-UDP-Packet-Analysis'
'Assingment_18_tcp'='TCP-Multithreaded-Chat'
'Assingment_19_udp'='UDP-Multithreaded-Chat'
}
$readme = @('# Computer Networks Lab','','Study reference reorganized from [Parag1337/cn](https://github.com/Parag1337/cn). Original source authors retain attribution. File contents are unchanged.','','## Experiments','')
foreach ($key in $names.Keys) {
  $from = Join-Path $src $key
  if (!(Test-Path -LiteralPath $from -PathType Container)) { throw "Missing source folder: $key" }
  $name = $names[$key]
  $to = Join-Path $dest $name
  Copy-Item -LiteralPath $from -Destination $to -Recurse
  $before = @(Get-ChildItem -LiteralPath $from -Recurse -File -Force)
  foreach ($f in $before) {
    $rel = $f.FullName.Substring($from.Length + 1)
    if ((Get-FileHash -LiteralPath $f.FullName).Hash -ne (Get-FileHash -LiteralPath (Join-Path $to $rel)).Hash) { throw "Hash mismatch: $rel" }
  }
  $label = $name.Replace('-', ' ')
  $line = "- [$label]($name/)"
  if ($key -eq 'Assingment_16_dns') { $line += ' (excluded from practical exam)' }
  $readme += $line
}
Get-ChildItem -LiteralPath $src -File -Force | Where-Object { $_.Name -ne 'README.md' } | Copy-Item -Destination $dest
$readme += @('','The source has no separate Wireshark packet capture folder for experiment 14. See the packet analysis folder for related material.','Check the original repository license or obtain author permission before republishing.')
$readme | Set-Content -LiteralPath (Join-Path $dest 'README.md') -Encoding UTF8
$out = Join-Path $root 'CN-Renamed.zip'
Compress-Archive -Path (Join-Path $dest '*') -DestinationPath $out
Write-Host "Prepared 18 folders. ZIP: $out" -ForegroundColor Green
Invoke-Item $dest
