# include "fbcunit.bi"

'' x86 -gen gas: expressions that need more registers than there are

SUITE( fbc_tests.optimizations.gas_register_pressure )

	dim shared as longint arr(0 to 15)

	function pass( byref k as long, byval x as longint ) as longint
		k += 1
		return x
	end function

	'' The register allocator spilled an operand (or the index register) of the
	'' instruction that it was allocating the other registers for
	TEST( longintOperands )
		dim as long k = 0
		dim as ubyte v1 = 142
		dim as ulongint v7 = 18170644608409239464ull, v15 = 16353001820561517125ull
		dim as long v12 = 1164183123
		dim as longint v14 = -2840824823443047677ll
		dim as ulong v13 = 853011ul
		dim as ushort v19 = 52622
		dim as double v27 = 616.6875
		dim as single v28 = 61.875

		for i as integer = 0 to 15
			arr(i) = i * 5000000000ll - 7
		next

		CU_ASSERT_EQUAL( pass( k, ((((culng(((v13 eqv v7) = (arr(v14 and 15) - v12))) - abs(((v19 * v1) eqv clngint(v27))))) and &hffffff) _
			\ (((((((((v15 xor 16) eqv clngint(0.5))) and &hffffff) mod ((((clngint(v28)) and &hffff)) or 1))) and &hffff)) or 1)) ), 320841 )

		'' all values alive at the same time, memory operands with an index
		dim as longint a = 1000001ll, b = 2000000002ll, c = -3
		dim as long i = 2, j = 5
		CU_ASSERT_EQUAL( (a + 1) * ((b + 2) - ((c + 3) * ((a - 4) - (arr(i) - arr(j))) + (arr(j) - arr(i)))), -13000025995999992ll )
		CU_ASSERT_EQUAL( (a + 1) - ((b + 2) - ((c + 3) - ((a - 4) - (arr(i and j) - arr(i or j))))), -36999999999ll )
		CU_ASSERT_EQUAL( (arr(i) + a) = ((arr(j) - b) - (arr(i) - (arr(j) + c))), FALSE )
	END_TEST

	'' "not (a < b)" with the result in ESI or EDI was the same as "a < b"
	#macro checkRelation( a, op, b, expected )
		scope
			dim as long p = 1, q = 2, r = 3, s = 4, t = 5
			CU_ASSERT_EQUAL( ((p + 1) * ((q + 2) + ((r + 3) - ((s + 4) * ((t + 5) - (a op b)))))), 2 * (4 + (6 - 8 * (10 - expected))) )
			CU_ASSERT_EQUAL( ((p + 1) * ((q + 2) + ((r + 3) - ((s + 4) * ((t + 5) - (not (a op b))))))), 2 * (4 + (6 - 8 * (10 - (not expected)))) )
		end scope
	#endmacro

	TEST( invertedFloatRelation )
		dim as double one = 1, two = 2, two2 = 2, zero = 0
		dim as double nan_ = zero / zero

		checkRelation( one, <, two, -1 )
		checkRelation( one, >, two, 0 )
		checkRelation( one, <=, two, -1 )
		checkRelation( one, >=, two, 0 )
		checkRelation( one, =, two, 0 )
		checkRelation( one, <>, two, -1 )

		checkRelation( two, <, one, 0 )
		checkRelation( two, >, one, -1 )
		checkRelation( two, <=, one, 0 )
		checkRelation( two, >=, one, -1 )

		checkRelation( two, <, two2, 0 )
		checkRelation( two, >, two2, 0 )
		checkRelation( two, <=, two2, -1 )
		checkRelation( two, >=, two2, -1 )
		checkRelation( two, =, two2, -1 )
		checkRelation( two, <>, two2, 0 )

		checkRelation( nan_, <, one, 0 )
		checkRelation( nan_, >, one, 0 )
		checkRelation( nan_, <=, one, 0 )
		checkRelation( nan_, >=, one, 0 )
		checkRelation( nan_, =, one, 0 )
		checkRelation( nan_, <>, one, -1 )
	END_TEST

	'' "if( a shl n )" relied on the flags of the shift, but a shift by 0 doesn't set them
	TEST( shiftByZeroAsCondition )
		dim as long a = 5, zero = 0, n = 31, ok = 0

		if( a shl (zero and 31) ) then ok += 1
		if( a shr (zero and 31) ) then ok += 2
		if( (a = 5) shl (zero and 31) ) then ok += 4
		if( (a and zero) shl zero ) then ok += 100
		a = 2
		if( a shr n ) then ok += 100
		if( a shr 1 ) then ok += 8
		if( a shr 2 ) then ok += 100
		CU_ASSERT_EQUAL( ok, 15 )
	END_TEST

END_SUITE
