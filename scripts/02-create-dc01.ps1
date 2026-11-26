# Cree la VM DC01 (controleur de domaine Windows Server 2022) du lab NovaCorp
$vb  = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$iso = "E:\work projects\homelab\iso\SERVER_EVAL_x64FRE_en-us.iso"
$vm  = "DC01"

# 1. VM de type Windows Server 2022 (active les optimisations adaptees)
& $vb createvm --name $vm --ostype Windows2022_64 --register

# 2. 3 Go de RAM (Desktop Experience), 2 coeurs
& $vb modifyvm $vm --memory 3072 --cpus 2 --vram 32 --graphicscontroller vboxsvga --ioapic on

# 3. Une seule carte reseau, branchee sur la zone SERVERS (derriere le firewall)
& $vb modifyvm $vm --nic1 intnet --intnet1 lan-servers --nictype1 82540EM

# 4. Disque de 50 Go (dynamique) + DVD d'installation
$vmdir = (& $vb showvminfo $vm --machinereadable | Select-String '^CfgFile=').ToString().Split('"')[1] | Split-Path
& $vb createmedium disk --filename "$vmdir\$vm.vdi" --size 51200 --format VDI
& $vb storagectl $vm --name SATA --add sata --controller IntelAhci
& $vb storageattach $vm --storagectl SATA --port 0 --device 0 --type hdd --medium "$vmdir\$vm.vdi"
& $vb storageattach $vm --storagectl SATA --port 1 --device 0 --type dvddrive --medium $iso

# 5. Demarrage : DVD puis disque
& $vb modifyvm $vm --boot1 dvd --boot2 disk --boot3 none --boot4 none
