#include "fbcunit.bi"

'' crt/unistd.bi stopped with "unsupported platform" on FreeBSD, and crt/pthread.bi
'' and crt/sched.bi failed to compile because crt/sys/types.bi had no __pid_t

#ifdef __FB_FREEBSD__

#include once "crt/sys/types.bi"
#include once "crt/unistd.bi"
#include once "crt/sched.bi"
#include once "crt/pthread.bi"

SUITE( fbc_tests.crt.freebsd_headers )

	TEST( typeSizes )
		CU_ASSERT_EQUAL( sizeof( pid_t ), 4 )
		CU_ASSERT_EQUAL( sizeof( uid_t ), 4 )
		CU_ASSERT_EQUAL( sizeof( gid_t ), 4 )
		CU_ASSERT_EQUAL( sizeof( mode_t ), 2 )
		CU_ASSERT_EQUAL( sizeof( off_t ), 8 )
		CU_ASSERT_EQUAL( sizeof( dev_t ), 8 )
		CU_ASSERT_EQUAL( sizeof( ino_t ), 8 )
		CU_ASSERT_EQUAL( sizeof( nlink_t ), 8 )
		CU_ASSERT_EQUAL( sizeof( ssize_t ), sizeof( any ptr ) )
		#if defined( __FB_64BIT__ ) or defined( __FB_ARM__ )
			CU_ASSERT_EQUAL( sizeof( time_t ), 8 )
		#else
			CU_ASSERT_EQUAL( sizeof( time_t ), 4 )
		#endif

		'' pointers to objects allocated by the library
		CU_ASSERT_EQUAL( sizeof( pthread_t ), sizeof( any ptr ) )
		CU_ASSERT_EQUAL( sizeof( pthread_mutex_t ), sizeof( any ptr ) )
		CU_ASSERT_EQUAL( sizeof( pthread_cond_t ), sizeof( any ptr ) )
		CU_ASSERT_EQUAL( sizeof( pthread_attr_t ), sizeof( any ptr ) )
	END_TEST

	TEST( unistd )
		dim as long fds(0 to 1)
		dim as zstring * 8 buffer

		CU_ASSERT( getpid( ) > 0 )
		CU_ASSERT_EQUAL( pipe_( @fds(0) ), 0 )
		CU_ASSERT_EQUAL( write_( fds(1), @"abc", 4 ), 4 )
		CU_ASSERT_EQUAL( read_( fds(0), @buffer, 4 ), 4 )
		CU_ASSERT_EQUAL( buffer, "abc" )
		CU_ASSERT_EQUAL( close_( fds(0) ), 0 )
		CU_ASSERT_EQUAL( close_( fds(1) ), 0 )
	END_TEST

	TEST( unistdConstants )
		'' options that FreeBSD doesn't support are -1
		CU_ASSERT_EQUAL( _POSIX_VERSION, 200112 )
		CU_ASSERT_EQUAL( _POSIX2_VERSION, 199212 )
		CU_ASSERT_EQUAL( _POSIX2_C_BIND, 200112 )
		CU_ASSERT_EQUAL( _POSIX2_C_DEV, -1 )
		CU_ASSERT_EQUAL( _POSIX2_SW_DEV, -1 )
		CU_ASSERT_EQUAL( _POSIX2_LOCALEDEF, -1 )
		CU_ASSERT_EQUAL( _XOPEN_SHM, 1 )
		CU_ASSERT_EQUAL( _XOPEN_UNIX, -1 )
		CU_ASSERT_EQUAL( _XOPEN_CRYPT, -1 )
		CU_ASSERT_EQUAL( _XOPEN_ENH_I18N, -1 )
		CU_ASSERT_EQUAL( _XOPEN_LEGACY, -1 )
	END_TEST

	TEST( sched )
		dim as sched_param param
		CU_ASSERT_EQUAL( sched_getparam( 0, @param ), 0 )
		CU_ASSERT_EQUAL( sched_getscheduler( 0 ), SCHED_OTHER )
	END_TEST

END_SUITE

#endif
