#include "fbcunit.bi"

'' The stack of a program must not be executable. On ELF targets every object
'' file needs a .note.GNU-stack section: if one of them has none, ld makes the
'' stack of the whole program executable (binutils 2.39 and later also warn
'' "missing .note.GNU-stack section implies executable stack").
'' gas64 did not emit the section, so every program built with -gen gas64 had
'' an executable stack.

SUITE( fbc_tests.crt.stack_not_executable )

	TEST( mainStack )
		#ifdef __FB_LINUX__
			dim as integer f = freefile( )
			if( open( "/proc/self/maps" for input as #f ) = 0 ) then
				dim as string ln
				dim as boolean found = false
				while( eof( f ) = false )
					line input #f, ln
					'' address perms offset dev inode [stack], perms is e.g. "rw-p"
					if( instr( ln, "[stack]" ) > 0 ) then
						found = true
						dim as integer i = instr( ln, " " )
						CU_ASSERT_EQUAL( mid( ln, i + 3, 1 ), "-" )
					end if
				wend
				close #f
				CU_ASSERT( found )
			end if
		#endif
	END_TEST

END_SUITE
