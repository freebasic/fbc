' TEST_MODE : FBCUNIT_COMPATIBLE

#include "fbcunit.bi"

'' On win64 rdi and rsi belong to the calling procedure. -gen gas64 uses them to
'' clear ('rep stosq') and to copy ('rep movsq') blocks of 129 to 2048 bytes.

#if defined( __FB_WIN32__ ) and defined( __FB_64BIT__ ) and defined( __FB_X86__ )

SUITE( fbc_tests.functions.win64_saved_registers )

	type BLOCK
		a(0 to 63) as longint
	end type

	dim shared as longint result

	private sub clear_block( byval d as any ptr, byval s as any ptr )
		dim as BLOCK b
		result = b.a(3)
	end sub

	private sub copy_block( byval d as BLOCK ptr, byval s as BLOCK ptr )
		*d = *s
	end sub

	private sub check( byval p as any ptr )
		dim as BLOCK src, dst
		dim as any ptr psrc = @src, pdst = @dst
		dim as longint old_rdi, old_rsi, new_rdi, new_rsi
		src.a(63) = 63
		asm
			mov [old_rdi], rdi
			mov [old_rsi], rsi
			mov rcx, [pdst]
			mov rdx, [psrc]
			mov rax, [p]
			mov rdi, 0x1234
			mov rsi, 0x5678
			sub rsp, 32
			call rax
			add rsp, 32
			mov [new_rdi], rdi
			mov [new_rsi], rsi
			mov rdi, [old_rdi]
			mov rsi, [old_rsi]
		end asm
		CU_ASSERT_EQUAL( new_rdi, &h1234 )
		CU_ASSERT_EQUAL( new_rsi, &h5678 )
		if( p = procptr( copy_block ) ) then
			CU_ASSERT_EQUAL( dst.a(63), 63 )
		end if
	end sub

	TEST( memfill )
		check( procptr( clear_block ) )
	END_TEST

	TEST( memcopy )
		check( procptr( copy_block ) )
	END_TEST

END_SUITE

#endif
