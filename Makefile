CC = i686-elf-gcc
AS = i686-elf-as
AR = i686-elf-ar

CFLAGS = -std=gnu99 -ffreestanding -Wall -Wextra -O2
DEBUG_CFLAGS = -std=gnu99 -ffreestanding -Wall -Wextra -O0 -g

KERNEL_DIR = kernel
LIBC_DIR = libc
ARCH_DIR = $(KERNEL_DIR)/arch/i386

KERNEL_SOURCES = \
	$(KERNEL_DIR)/kernel/kernel.c \
	$(ARCH_DIR)/tty.c

KERNEL_OBJECTS = \
	$(KERNEL_DIR)/kernel/kernel.o \
	$(ARCH_DIR)/boot.o \
	$(ARCH_DIR)/tty.o

LIBC_OBJECTS = \
	$(LIBC_DIR)/stdio/printf.o \
	$(LIBC_DIR)/stdio/putchar.o \
	$(LIBC_DIR)/stdio/puts.o \
	$(LIBC_DIR)/stdlib/abort.o \
	$(LIBC_DIR)/string/memcmp.o \
	$(LIBC_DIR)/string/memcpy.o \
	$(LIBC_DIR)/string/memmove.o \
	$(LIBC_DIR)/string/memset.o \
	$(LIBC_DIR)/string/strlen.o

INCLUDES = -I$(KERNEL_DIR)/include -I$(LIBC_DIR)/include

# create object files
$(ARCH_DIR)/boot.o: $(ARCH_DIR)/boot.s
	$(AS) $< -o $@

$(KERNEL_DIR)/kernel/kernel.o: $(KERNEL_DIR)/kernel/kernel.c
	$(CC) -c $< -o $@ $(CFLAGS) $(INCLUDES)

$(ARCH_DIR)/tty.o: $(ARCH_DIR)/tty.c
	$(CC) -c $< -o $@ $(CFLAGS) $(INCLUDES)

$(LIBC_DIR)/stdio/%.o: $(LIBC_DIR)/stdio/%.c
	$(CC) -c $< -o $@ $(CFLAGS) -I$(LIBC_DIR)/include

$(LIBC_DIR)/stdlib/%.o: $(LIBC_DIR)/stdlib/%.c
	$(CC) -c $< -o $@ $(CFLAGS) -I$(LIBC_DIR)/include

$(LIBC_DIR)/string/%.o: $(LIBC_DIR)/string/%.c
	$(CC) -c $< -o $@ $(CFLAGS) -I$(LIBC_DIR)/include

# build binaries
emberos: $(KERNEL_OBJECTS) $(LIBC_OBJECTS) $(ARCH_DIR)/linker.ld
	$(CC) -T $(ARCH_DIR)/linker.ld -o $@ \
		-ffreestanding -O2 -nostdlib \
		$(KERNEL_OBJECTS) $(LIBC_OBJECTS) -lgcc

emberos-debug: $(KERNEL_OBJECTS) $(LIBC_OBJECTS) $(ARCH_DIR)/linker.ld
	$(CC) -T $(ARCH_DIR)/linker.ld -o $@ \
		-ffreestanding -O0 -nostdlib -g \
		$(KERNEL_OBJECTS) $(LIBC_OBJECTS) -lgcc

# build iso images
emberos.iso: emberos boot/grub/grub.cfg
	grub-mkrescue -o $@ boot/grub/grub.cfg=boot/grub/grub.cfg boot/emberos=emberos

emberos-debug.iso: emberos-debug boot/grub/grub.cfg
	grub-mkrescue -o $@ boot/grub/grub.cfg=boot/grub/grub.cfg boot/emberos=emberos-debug

# run scripts
run: emberos.iso
	qemu-system-i386 -cdrom emberos.iso

debug: emberos-debug.iso
	qemu-system-i386 -cdrom emberos-debug.iso -s -S

clean:
	rm -f emberos emberos-debug emberos.iso emberos-debug.iso
	rm -f $(KERNEL_OBJECTS) $(LIBC_OBJECTS)

.PHONY: run debug clean