''
''
'' sys\types
''
''
''
''
''
#ifndef __crt_sys_freebsd_types_bi__
#define __crt_sys_freebsd_types_bi__

#include once "crt/long.bi"

type __int8_t as byte
type __uint8_t as ubyte
type __int16_t as short
type __uint16_t as ushort
type __int32_t as long
type __uint32_t as ulong
type __int64_t as longint
type __uint64_t as ulongint

'' 32bit x86 is the only one with a 32bit time_t and an unsigned long clock_t
#if defined(__FB_64BIT__) or defined(__FB_ARM__)
type __clock_t as long
type __time_t as longint
#else
type __clock_t as ulong
type __time_t as long
#endif

'' FreeBSD 12 and newer: 64bit dev_t, ino_t and nlink_t
type __dev_t as ulongint
type __ino_t as ulongint
type __nlink_t as ulongint
type __uid_t as ulong
type __gid_t as ulong
type __id_t as longint
type __mode_t as ushort
type __off_t as longint
type __pid_t as long
type __key_t as clong
type __useconds_t as ulong
type __suseconds_t as clong
type __clockid_t as long
type __blksize_t as long
type __blkcnt_t as longint
type __fsblkcnt_t as ulongint
type __fsfilcnt_t as ulongint
type __rlim_t as longint
type __ssize_t as integer
type __intptr_t as integer
type __socklen_t as ulong
type __caddr_t as byte ptr

union __mstate_t
	as ubyte __mbstate8(0 to 127)
	as ulongint _mbstateL
end union

type dev_t as __dev_t
type ino_t as __ino_t
type nlink_t as __nlink_t
type uid_t as __uid_t
type gid_t as __gid_t
type mode_t as __mode_t
type off_t as __off_t
type pid_t as __pid_t
#ifndef ssize_t
type ssize_t as __ssize_t
#endif

#include once "crt/time.bi"
#include once "crt/stddef.bi"

type int8_t as byte
type int16_t as short
type int32_t as long
type int64_t as longint
type u_int8_t as ubyte
type u_int16_t as ushort
type u_int32_t as ulong
type u_int64_t as ulongint

type blkcnt_t as __blkcnt_t
type fsblkcnt_t as __fsblkcnt_t
type fsfilcnt_t as __fsfilcnt_t

#endif
