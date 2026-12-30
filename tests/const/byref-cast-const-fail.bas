' TEST_MODE : COMPILE_ONLY_FAIL

type foo
	as integer i
	declare operator cast() byref as const integer
end type

operator foo.cast() byref as const integer
	return this.i
end operator

sub violate(byref k as integer)
	k = 1337
end sub

dim as foo i
violate(i)
