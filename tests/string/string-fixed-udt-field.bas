#include "fbcunit.bi"

'' A STRING * N field of a UDT is filled with spaces, also when the UDT
'' is a field of another UDT that has a constructor (the field is then
'' initialized by the parent constructor, without an initializer tree)

namespace fbc_tests.string_.string_fixed_udt_field

type A
	s as string * 4
end type

type M          '' fixed-length string mixed with a number
	s as string * 4
	i as integer
end type

type N          '' nested twice
	a as A
end type

type B
	x as string '' B gets an implicit constructor
	a as A
	m as M
	n as N
	arr(1 to 2) as A
	s8 as string * 8
end type

type C
	a as A
	declare constructor()
end type

constructor C()
end constructor

type A2         '' 8 bytes, no constructor
	arr(1 to 2) as A
end type

type A3         '' 12 bytes, no constructor
	s as string * 12
end type

'' composition cases from fxm's report on the forum
type UDT0  '' no implicit default constructor
	s0 as string * 1
end type
type UDT1  '' implicit default constructor
	i1 as integer
	s1 as string * 1
end type
type UDT2
	u0 as UDT0
end type
type UDT3
	s3 as string * 1
	u0 as UDT0
end type
type UDT4  '' implicit default constructor, UDT0 field was filled with 0
	i4 as integer
	u0 as UDT0
end type
type UDT5  '' implicit default constructor, UDT0 field was filled with 0
	i5 as integer
	s5 as string * 1
	u0 as UDT0
end type
type UDT6
	u1 as UDT1
end type
type UDT7
	s7 as string * 1
	u1 as UDT1
end type
type UDT8
	i8 as integer
	u1 as UDT1
end type
type UDT9
	i9 as integer
	s9 as string * 1
	u1 as UDT1
end type

private function isFilled( byval p as const ubyte ptr, byval n as integer ) as boolean
	for i as integer = 0 to n - 1
		if( p[i] <> 32 ) then
			return false
		end if
	next
	return true
end function

#define FILLED( x ) isFilled( cast( const ubyte ptr, @(x) ), sizeof(x) )

SUITE( fbc_tests.string_.string_fixed_udt_field )

	TEST( field_of_udt_with_ctor )
		dim b as B
		CU_ASSERT( FILLED( b.a.s ) )
		CU_ASSERT( FILLED( b.m.s ) )
		CU_ASSERT( b.m.i = 0 )
		CU_ASSERT( FILLED( b.n.a.s ) )
		CU_ASSERT( FILLED( b.arr(1).s ) )
		CU_ASSERT( FILLED( b.arr(2).s ) )
		CU_ASSERT( FILLED( b.s8 ) )
		CU_ASSERT( len( b.x ) = 0 )
	END_TEST

	TEST( field_of_udt_with_explicit_ctor )
		dim c as C
		CU_ASSERT( FILLED( c.a.s ) )
	END_TEST

	TEST( new_udt )
		dim pb as B ptr = new B
		CU_ASSERT( FILLED( pb->a.s ) )
		CU_ASSERT( FILLED( pb->n.a.s ) )
		CU_ASSERT( FILLED( pb->arr(2).s ) )
		pb->x = "abc"
		CU_ASSERT( pb->x = "abc" )
		delete pb
	END_TEST

	TEST( local_udt_without_ctor )
		dim k as integer = 7
		dim x as A2
		dim y as A3
		dim w as string * 8
		dim z as integer = 9
		CU_ASSERT( FILLED( x.arr(1).s ) )
		CU_ASSERT( FILLED( x.arr(2).s ) )
		CU_ASSERT( FILLED( y.s ) )
		CU_ASSERT( FILLED( w ) )
		CU_ASSERT( k = 7 )
		CU_ASSERT( z = 9 )
	END_TEST

	TEST( composition )
		dim u0 as UDT0 : CU_ASSERT( u0.s0[0] = 32 )
		dim u1 as UDT1 : CU_ASSERT( u1.s1[0] = 32 )
		dim u2 as UDT2 : CU_ASSERT( u2.u0.s0[0] = 32 )
		dim u3 as UDT3 : CU_ASSERT( u3.s3[0] = 32 ) : CU_ASSERT( u3.u0.s0[0] = 32 )
		dim u4 as UDT4 : CU_ASSERT( u4.u0.s0[0] = 32 ) : CU_ASSERT( u4.i4 = 0 )
		dim u5 as UDT5 : CU_ASSERT( u5.s5[0] = 32 ) : CU_ASSERT( u5.u0.s0[0] = 32 )
		dim u6 as UDT6 : CU_ASSERT( u6.u1.s1[0] = 32 )
		dim u7 as UDT7 : CU_ASSERT( u7.s7[0] = 32 ) : CU_ASSERT( u7.u1.s1[0] = 32 )
		dim u8 as UDT8 : CU_ASSERT( u8.u1.s1[0] = 32 )
		dim u9 as UDT9 : CU_ASSERT( u9.s9[0] = 32 ) : CU_ASSERT( u9.u1.s1[0] = 32 )
	END_TEST

END_SUITE

end namespace
