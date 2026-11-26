# Cree la VM WEB01 (serveur web Debian + Nginx) du lab NovaCorp
$vb  = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$iso = "E:\work projects\homelab\iso\debian-13.7.0-amd64-netinst.iso"
$vm  = "WEB01"

# 1. VM de type Debian 64 bits
& $vb createvm --name $vm --ostype Debian_64 --register

# 2. Ressources : 1 Go de RAM pendant l'installation (on pourra descendre a 512 Mo ensuite), 1 coeur
& $vb modifyvm $vm --memory 1024 --cpus 1 --vram 16 --graphicscontroller vmsvga --ioapic on

# 3. Carte reseau en NAT POUR L'INSTALLATION SEULEMENT : elle donne un acces direct a Internet
#    (telechargement de Debian et de Nginx). Ensuite on la rebranchera sur le switch "dmz".
& $vb modifyvm $vm --nic1 nat --nictype1 82540EM

# 4. Disque de 8 Go (dynamique) + DVD d'installation
$vmdir = (& $vb showvminfo $vm --machinereadable | Select-String '^CfgFile=').ToString().Split('"')[1] | Split-Path
& $vb createmedium disk --filename "$vmdir\$vm.vdi" --size 8192 --format VDI
& $vb storagectl $vm --name SATA --add sata --controller IntelAhci
& $vb storageattach $vm --storagectl SATA --port 0 --device 0 --type hdd --medium "$vmdir\$vm.vdi"
& $vb storageattach $vm --storagectl SATA --port 1 --device 0 --type dvddrive --medium $iso

# 5. Demarrage : DVD puis disque
& $vb modifyvm $vm --boot1 dvd --boot2 disk --boot3 none --boot4 none
