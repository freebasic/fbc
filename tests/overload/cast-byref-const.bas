#include "fbcunit.bi"

SUITE( fbc_tests.operators.cast_byref_const )

	Type foo1
		As Integer i = 10
		Declare Operator Cast() As Integer
		Declare Operator Cast() ByRef As Const Integer
	End Type

	Operator foo1.Cast() As Integer
		Return i + 1
	End Operator

	Operator foo1.Cast() ByRef As Const Integer
		Return This.i
	End Operator

	Type foo2
		As Integer i = 10
		Declare Operator Cast() byref As Integer
		Declare Operator Cast() ByRef As Const Integer
	End Type

	Operator foo2.Cast() ByRef as Integer
		Return This.i
	End Operator

	Operator foo2.Cast() ByRef As Const Integer
		Return This.i
	End Operator


	Private Function takeByVal( ByVal x As Integer ) As Integer
		Return x
	End Function
	
	Private Function takeByRef( Byref x As Integer ) byref As Integer
		Return x
	End Function

	Private Function takeByRefConst( ByRef x As Const Integer ) As Const Integer Ptr
		Return @x
	End Function
	
	Private Function forwardByRefConst( ByRef x As Const Integer ) ByRef As Const Integer
		Return x
	End Function

	TEST( case_foo1 )
		Dim As foo1 a

		'' 1. Invokes Cast() As Integer (by value -> returns i + 1 = 11)
		Dim As Integer valCopy = a
		CU_ASSERT_EQUAL( valCopy, 11 )
		CU_ASSERT_EQUAL( takeByVal( a ), 11 )
		CU_ASSERT_EQUAL( Cast( Integer, a ), 11 )

		'' 2. Invokes Cast() ByRef As Const Integer (by const ref -> returns This.i = 10)
		CU_ASSERT_EQUAL( takeByRefConst( a ), @a.i )
		CU_ASSERT_EQUAL( @Cast( Const Integer, a ), @a.i )
		CU_ASSERT_EQUAL( Cast( Const Integer, a ), 10 )
		
		'' Binding a local Dim ByRef via a helper returning ByRef As Const Integer
		Dim ByRef As Const Integer refConst = forwardByRefConst( a )
		CU_ASSERT_EQUAL( refConst, 10 )
		CU_ASSERT_EQUAL( @refConst, @a.i )
	END_TEST
	
	TEST( case_foo2 )
		Dim As foo2 a
		
		CU_ASSERT_EQUAL( takeByRef( a ), a.i )
		CU_ASSERT_EQUAL( @Cast( Integer, a ), @a.i )
		CU_ASSERT_EQUAL( Cast( Integer, a ), 10 )
	END_TEST

END_SUITE
