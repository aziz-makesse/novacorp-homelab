# Cree la VM PC01 (poste employe Windows 11) du lab NovaCorp
$vb  = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$iso = "E:\work projects\homelab\iso\26300.9457.260913-1737.26h2_ge_release_svc_refresh_CLIENTENTERPRISEEVAL_OEMRET_x64FRE_en-us.iso"
$vm  = "PC01"

# 1. VM de type Windows 11 : demarrage UEFI + puce TPM 2.0 virtuelle (exigences de Windows 11)
& $vb createvm --name $vm --ostype Windows11_64 --register
& $vb modifyvm $vm --firmware efi --tpm-type 2.0

# 2. Ressources : 4 Go de RAM (minimum Windows 11), 2 coeurs
& $vb modifyvm $vm --memory 4096 --cpus 2 --vram 128 --graphicscontroller vboxsvga --ioapic on

# 3. Une seule carte reseau, branchee sur la zone LAN_USERS (derriere le firewall)
& $vb modifyvm $vm --nic1 intnet --intnet1 lan-users --nictype1 82540EM

# 4. Disque de 64 Go (dynamique, minimum Windows 11) + DVD d'installation
$vmdir = (& $vb showvminfo $vm --machinereadable | Select-String '^CfgFile=').ToString().Split('"')[1] | Split-Path
& $vb createmedium disk --filename "$vmdir\$vm.vdi" --size 65536 --format VDI
& $vb storagectl $vm --name SATA --add sata --controller IntelAhci
& $vb storageattach $vm --storagectl SATA --port 0 --device 0 --type hdd --medium "$vmdir\$vm.vdi"
& $vb storageattach $vm --storagectl SATA --port 1 --device 0 --type dvddrive --medium $iso

# 5. Demarrage : DVD puis disque
& $vb modifyvm $vm --boot1 dvd --boot2 disk --boot3 none --boot4 none
