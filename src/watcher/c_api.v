module watcher

#include <sys/inotify.h>
#include <fcntl.h>

const in_close_write = u32(0x00000008)
const in_create      = u32(0x00000100)
const in_delete      = u32(0x00000200)
const in_moved_from  = u32(0x00000040)
const in_moved_to    = u32(0x00000080)
const in_isdir       = u32(0x40000000)

struct C.inotify_event {
mut:
	wd     int
	mask   u32
	cookie u32
	len    u32
}

fn C.inotify_init() int
fn C.inotify_add_watch(fd int, pathname &char, mask u32) int
fn C.read(fd int, buf voidptr, count usize) isize
fn C.close(fd int) int
fn C.fcntl(fd int, cmd int, arg int) int
