umount /mnt/e /mnt/w /mnt/f 2>/dev/null; wipefs -qaf /dev/vda; sgdisk -Z /dev/vda >/dev/null
sgdisk -n1:0:+300M -t1:ef00 -n2:0:+18G -t2:0700 -c2:"Basic data partition" -n3:0:+1G -t3:8300 -n4:0:0 -t4:8300 /dev/vda | tail -1
partprobe /dev/vda; sleep 1.5
mkfs.fat -F32 /dev/vda1 >/dev/null; mkfs.ntfs -Q -L Windows /dev/vda2 2>&1 | tail -1; mkfs.ext4 -qF /dev/vda3; mkfs.btrfs -qf -L fedora /dev/vda4
mkdir -p /mnt/w /mnt/f /mnt/e; mount /dev/vda1 /mnt/e; mkdir -p /mnt/e/EFI/Microsoft/Boot /mnt/e/EFI/fedora; echo win > /mnt/e/EFI/Microsoft/Boot/bootmgfw.efi; echo fed > /mnt/e/EFI/fedora/shimx64.efi
mount -t ntfs3 /dev/vda2 /mnt/w || mount -t ntfs-3g /dev/vda2 /mnt/w; mkdir -p /mnt/w/Windows/System32 /mnt/w/Users/tester; head -c 300M /dev/urandom > /mnt/w/Users/tester/big.bin; sha256sum /mnt/w/Users/tester/big.bin
mount /dev/vda4 /mnt/f; btrfs -q subvolume create /mnt/f/root; mkdir -p /mnt/f/root/etc; printf 'NAME="Fedora Linux"\nID=fedora\nPRETTY_NAME="Fedora Linux 43 (Workstation Edition)"\n' > /mnt/f/root/etc/os-release; sync; umount /mnt/e /mnt/w /mnt/f; lsblk -o NAME,SIZE,FSTYPE,LABEL /dev/vda; os-prober
