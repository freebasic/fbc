#include "fbcunit.bi"

SUITE( fbc_tests.overload_.cast_print_string_zstring_ptr )

	type UdtBoth
		as zstring ptr d
		as integer l
		as integer s
		as integer called_zstr
		as integer called_str

		declare constructor()
		declare destructor()
		declare operator cast() as zstring ptr
		declare operator cast() byref as const string
	end type

	constructor UdtBoth()
		this.s = 6
		this.d = callocate( this.s )
		*this.d = "Hello"
		this.l = 5
		this.called_zstr = 0
		this.called_str = 0
	end constructor

	destructor UdtBoth()
		deallocate( this.d )
		this.d = 0
		this.l = 0
		this.s = 0
	end destructor

	operator UdtBoth.cast() as zstring ptr
		this.called_zstr += 1
		return this.d
	end operator

	operator UdtBoth.cast() byref as const string
		this.called_str += 1
		return *cptr( string ptr, @this )
	end operator

	type UdtZstrOnly
		as zstring ptr d
		as integer called_zstr

		declare constructor()
		declare destructor()
		declare operator cast() as zstring ptr
	end type

	constructor UdtZstrOnly()
		this.d = callocate( 6 )
		*this.d = "Hello"
		this.called_zstr = 0
	end constructor

	destructor UdtZstrOnly()
		deallocate( this.d )
		this.d = 0
	end destructor

	operator UdtZstrOnly.cast() as zstring ptr
		this.called_zstr += 1
		return this.d
	end operator

	TEST( default )
		dim as UdtBoth a
		print a
		CU_ASSERT_EQUAL( a.called_str, 1 )
		CU_ASSERT_EQUAL( a.called_zstr, 0 )

		dim as UdtZstrOnly b
		print b
		CU_ASSERT_EQUAL( b.called_zstr, 1 )
	END_TEST

END_SUITE