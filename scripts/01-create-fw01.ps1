# Cree la VM FW01 (firewall OPNsense) du lab NovaCorp
$vb  = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$iso = "E:\work projects\homelab\iso\OPNsense-26.7-dvd-amd64.iso"
$vm  = "FW01"

# 1. Creer et enregistrer la VM (type FreeBSD 64 bits : OPNsense est base sur FreeBSD)
& $vb createvm --name $vm --ostype FreeBSD_64 --register

# 2. Ressources : 1,5 Go de RAM, 2 coeurs, carte graphique minimale
& $vb modifyvm $vm --memory 1536 --cpus 2 --vram 16 --graphicscontroller vmsvga

# 3. Cinq cartes reseau, une par zone. Carte Intel (reconnue nativement par FreeBSD).
& $vb modifyvm $vm --nic1 nat       --nictype1 82540EM          # WAN  : sortie Internet (NAT VirtualBox)
& $vb modifyvm $vm --nic2 intnet --intnet2 lan-users   --nictype2 82540EM   # LAN-USERS
& $vb modifyvm $vm --nic3 intnet --intnet3 lan-servers --nictype3 82540EM   # LAN-SERVERS
& $vb modifyvm $vm --nic4 intnet --intnet4 dmz         --nictype4 82540EM   # DMZ
& $vb modifyvm $vm --nic5 intnet --intnet5 mgmt        --nictype5 82540EM   # MGMT

# 4. Disque dur virtuel de 16 Go (alloue dynamiquement) + controleur SATA
$vmdir = (& $vb showvminfo $vm --machinereadable | Select-String '^CfgFile=').ToString().Split('"')[1] | Split-Path
& $vb createmedium disk --filename "$vmdir\$vm.vdi" --size 16384 --format VDI
& $vb storagectl $vm --name SATA --add sata --controller IntelAhci
& $vb storageattach $vm --storagectl SATA --port 0 --device 0 --type hdd --medium "$vmdir\$vm.vdi"
& $vb storageattach $vm --storagectl SATA --port 1 --device 0 --type dvddrive --medium $iso

# 5. Demarrer depuis le DVD d'abord
& $vb modifyvm $vm --boot1 dvd --boot2 disk --boot3 none --boot4 none
