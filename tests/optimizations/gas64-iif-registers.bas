#include "fbcunit.bi"

'' gas64: a register used after a nested IIF() was saved in only one of the
'' branches, so the expression had a wrong result if the other one was taken

SUITE( fbc_tests.optimizations.gas64_iif_registers )

	dim shared as integer g

	type T
		w as integer
		x as integer
		y as integer
	end type

	private function fi( byval a as integer, byval b as integer ) as integer
		return a * 2 - b
	end function

	private function expr1( byval a as integer, byval b as integer, byval c as integer, byval d as integer, _
		byval p as integer ptr, byval i as integer, byval e as double, byval h as double ) as integer
		dim as T v = ( 1, a, b )
		dim as T ptr q = @v
		return (cint( (h - e) ) - iif( (iif( (p[i] < q->y), p[i], p[i] + 1 ) < (a * p[1])), iif( (e > 1.5), q->y, g + 1 ), fi( q->y, d ) + 1 ))
	end function

	private function expr2( byval a as integer, byval b as integer, byval c as integer, byval d as integer, _
		byval p as integer ptr, byval i as integer ) as integer
		dim as T v = ( 1, a, b )
		dim as T ptr q = @v
		dim as integer ar(0 to 3) = { 0, 0, 9, 0 }
		return ((iif( (7 <> d), c, p[i] + 1 ) + (b and q->y)) + iif( (iif( (p[i] = g), v.x, p[i] + 1 ) > (p[i] + p[1])), iif( (q->y <> p[i]), a, p[1] + 1 ), fi( a, ar(i) ) + 1 ))
	end function

	'' the same expressions in single steps
	private function check1( byval a as integer, byval b as integer, byval d as integer, _
		byval p as integer ptr, byval i as integer, byval e as double, byval h as double ) as integer
		dim as integer l = p[i], r
		if( p[i] >= b ) then l += 1
		if( l < a * p[1] ) then
			if( e > 1.5 ) then r = b else r = g + 1
		else
			r = fi( b, d ) + 1
		end if
		dim as integer n = cint( h - e )
		return n - r
	end function

	private function check2( byval a as integer, byval b as integer, byval c as integer, byval d as integer, _
		byval p as integer ptr, byval i as integer ) as integer
		dim as integer n = p[i] + 1, l = p[i] + 1, r
		if( d <> 7 ) then n = c
		if( p[i] = g ) then l = a
		if( l > p[i] + p[1] ) then
			if( b <> p[i] ) then r = a else r = p[1] + 1
		else
			r = fi( a, 9 ) + 1
		end if
		return n + (b and b) + r
	end function

	TEST( nested )
		dim as integer z(0 to 3) = { 3, -5, 11, 2 }
		for k as integer = -6 to 6
			g = k * 2
			CU_ASSERT_EQUAL( expr1( k, 2, -k, 5, @z(0), 2, k, 1.25 ), check1( k, 2, 5, @z(0), 2, k, 1.25 ) )
			CU_ASSERT_EQUAL( expr2( k, 2, -k, 5, @z(0), 2 ), check2( k, 2, -k, 5, @z(0), 2 ) )
		next
	END_TEST

END_SUITE
