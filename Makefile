emberos: boot.s kernel.c linker.ld
	i686-elf-as boot.s -o boot.o
	i686-elf-gcc -c kernel.c -o kernel.o -std=gnu99 -ffreestanding -O2 -Wall -Wextra
	i686-elf-gcc -T linker.ld -o emberos -ffreestanding -O2 -nostdlib boot.o kernel.o -lgcc

emberos-debug: boot.s kernel.c linker.ld
	i686-elf-as boot.s -o boot.o
	i686-elf-gcc -c kernel.c -o kernel.o -std=gnu99 -ffreestanding -O0 -Wall -Wextra -g
	i686-elf-gcc -T linker.ld -o emberos-debug -ffreestanding -O0 -nostdlib boot.o kernel.o -lgcc -g

emberos.iso: emberos boot/grub/grub.cfg
	grub-mkrescue -o $@ boot/grub/grub.cfg=boot/grub/grub.cfg boot/emberos=emberos

emberos-debug.iso: emberos-debug boot/grub/grub.cfg
	grub-mkrescue -o emberos-debug.iso boot/grub/grub.cfg=boot/grub/grub.cfg boot/emberos=emberos

run: emberos.iso
	qemu-system-i386 -cdrom emberos.iso

debug: emberos-debug.iso
	qemu-system-i386 -cdrom emberos-debug.iso -s -S

.PHONY: run debug