#include "fbcunit.bi"

'' gas64: copy of an UDT when the address of the source or of the destination
'' is stored in memory (array of pointers, pointer in a field ...)
'' - the source was not handled with an index: the compiler crashed
'' - with 1, 2, 4 or 8 bytes the pointer itself was copied or overwritten
''   instead of the data

SUITE( fbc_tests.optimizations.gas64_memcopy_address )

	#macro hDeclareTest( N )
		type T##N field = 1
			b(0 to N-1) as ubyte
		end type

		type H##N
			x as integer
			p as T##N ptr
			a(0 to 3) as T##N ptr
		end type

		dim shared as T##N ptr sharedsrc##N(0 to 3), shareddst##N(0 to 3)

		private sub hFill##N( byref v as T##N, byval seed as integer )
			for i as integer = 0 to N-1
				v.b(i) = (i * 7 + seed) and 255
			next
		end sub

		'' compare and reset the destination
		private sub hCheck##N( byref dst as T##N, byref src as T##N )
			dim as integer differences
			for i as integer = 0 to N-1
				differences += abs( dst.b(i) <> src.b(i) )
				dst.b(i) = 0
			next
			CU_ASSERT_EQUAL( differences, 0 )
		end sub

		private sub hCopy##N( byval k as integer, byval j as integer )
			dim as T##N src(0 to 3), dst(0 to 3), d
			dim as T##N ptr ps(0 to 3), pd(0 to 3), pvar = @src(k)
			dim as any ptr pa(0 to 3)
			dim as H##N h, hdst
			dim as T##N ptr ptr pp = @ps(0)
			dim as H##N ptr hp = @h, hpdst = @hdst

			for i as integer = 0 to 3
				hFill##N( src(i), 11 * (i + 1) )
				ps(i) = @src(i)
				pa(i) = @src(i)
				h.a(i) = @src(i)
				sharedsrc##N(i) = @src(i)
				pd(i) = @dst(i)
				shareddst##N(i) = @dst(i)
			next
			h.p = @src(k)
			hdst.p = @dst(j)

			'' source
			d = *ps(k)                     : hCheck##N( d, src(k) )
			d = *cast( T##N ptr, pa(k) )   : hCheck##N( d, src(k) )
			d = *sharedsrc##N(k)           : hCheck##N( d, src(k) )
			d = *hp->p                     : hCheck##N( d, src(k) )
			d = *hp->a(k)                  : hCheck##N( d, src(k) )
			d = *pp[k]                     : hCheck##N( d, src(k) )
			d = *pvar                      : hCheck##N( d, src(k) )

			'' destination
			*pd(j) = src(k)                : hCheck##N( dst(j), src(k) )
			*shareddst##N(j) = src(k)      : hCheck##N( dst(j), src(k) )
			*hpdst->p = src(k)             : hCheck##N( dst(j), src(k) )

			'' both
			dst(j) = *cast( T##N ptr, pa(k) ) : hCheck##N( dst(j), src(k) )
			*pd(j) = *ps(k)                : hCheck##N( dst(j), src(k) )
			*shareddst##N(j) = *sharedsrc##N(k) : hCheck##N( dst(j), src(k) )
			*hpdst->p = *hp->p             : hCheck##N( dst(j), src(k) )

			'' the pointers are not changed
			for i as integer = 0 to 3
				CU_ASSERT_EQUAL( ps(i), @src(i) )
				CU_ASSERT_EQUAL( pd(i), @dst(i) )
				CU_ASSERT_EQUAL( shareddst##N(i), @dst(i) )
			next
			CU_ASSERT_EQUAL( hdst.p, @dst(j) )
		end sub

		TEST( bytes##N )
			hCopy##N( 2, 1 )
			hCopy##N( 0, 3 )
		END_TEST
	#endmacro

	hDeclareTest( 1 )
	hDeclareTest( 2 )
	hDeclareTest( 3 )
	hDeclareTest( 4 )
	hDeclareTest( 5 )
	hDeclareTest( 8 )
	hDeclareTest( 12 )
	hDeclareTest( 16 )
	hDeclareTest( 40 )
	hDeclareTest( 200 )
	hDeclareTest( 3000 )

END_SUITE
