#include "fbcunit.bi"

'' crt/errno.bi had the error numbers of windows on Linux and FreeBSD and none
'' on darwin, and errno was declared as a variable on FreeBSD, but every thread
'' has its own

#if defined( __FB_LINUX__ ) or defined( __FB_FREEBSD__ ) or defined( __FB_DARWIN__ )

#include once "crt/errno.bi"
#include once "crt/string.bi"

declare function rmdir_ cdecl alias "rmdir" ( byval path as zstring ptr ) as long

SUITE( fbc_tests.crt.errno_ )

	dim shared as long thread_errno

	sub worker( byval p as any ptr )
		rmdir_( "./crt/no-such-directory" )
		thread_errno = errno
	end sub

	TEST( numbers )
		CU_ASSERT_EQUAL( *strerror( EAGAIN ), "Resource temporarily unavailable" )
		CU_ASSERT_EQUAL( *strerror( EDEADLK ), "Resource deadlock avoided" )
		CU_ASSERT_EQUAL( *strerror( ENAMETOOLONG ), "File name too long" )
		CU_ASSERT_EQUAL( *strerror( ENOLCK ), "No locks available" )
		CU_ASSERT_EQUAL( *strerror( ENOSYS ), "Function not implemented" )
		CU_ASSERT_EQUAL( *strerror( ENOTEMPTY ), "Directory not empty" )
		'' the message is not the same in all C libraries
		#if defined( __FB_LINUX__ )
			CU_ASSERT_EQUAL( EILSEQ, 84 )
		#elseif defined( __FB_DARWIN__ )
			CU_ASSERT_EQUAL( EILSEQ, 92 )
		#else
			CU_ASSERT_EQUAL( EILSEQ, 86 )
		#endif
	END_TEST

	TEST( lastError )
		errno = 0
		CU_ASSERT_EQUAL( rmdir_( string( 300, "a" ) ), -1 )
		CU_ASSERT_EQUAL( errno, ENAMETOOLONG )

		'' the error of the thread doesn't change the one of this thread
		threadwait( threadcreate( @worker ) )
		CU_ASSERT_EQUAL( thread_errno, ENOENT )
		CU_ASSERT_EQUAL( errno, ENAMETOOLONG )
	END_TEST

END_SUITE

#endif
