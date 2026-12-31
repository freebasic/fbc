' TEST_MODE : COMPILE_AND_RUN_OK

'' EXEC and CHAIN with spaces in the path of the program (RUN uses the same code,
'' but it does not return, so there is no exit code to check).
''
'' On windows the path was split at its spaces when it has no short (8.3) name:
'' the program was started, but its argv[0] was only the first part of the path
'' and the rest of the path was passed as additional arguments.
''
'' The program copies itself to a directory with spaces and starts the copy. On
'' volumes that have 8.3 names the short path is used, the test passes there with
'' the old rtlib too.

#if defined( __FB_WIN32__ )

#include "file.bi"
#include "windows.bi"

const COPY_NAME = "exec path spaces.exe"

'' Is this the copy? argv[0] can't be used, that's what is tested
dim as zstring * (MAX_PATH + 1) module
GetModuleFileName( NULL, @module, MAX_PATH )

dim as string exe = module
dim as string longname
scope
	dim as zstring * (MAX_PATH + 1) buffer
	if( GetLongPathName( module, @buffer, MAX_PATH ) > 0 ) then
		longname = buffer
	else
		longname = exe
	end if
end scope

if( lcase( right( longname, len( COPY_NAME ) ) ) = COPY_NAME ) then

	'' The arguments must arrive unchanged, and argv[0] must be the whole path
	if( lcase( command( 0 ) ) <> lcase( exe ) ) then end 10

	select case( environ( "FB_TEST_EXEC_PATH_SPACES" ) )
	case "args"
		if( __FB_ARGC__ <> 4 ) then end 11
		if( command( 1 ) <> "one" ) then end 12
		if( command( 2 ) <> "two three" ) then end 13
		if( command( 3 ) <> "four" ) then end 14
	case "noargs"
		if( __FB_ARGC__ <> 1 ) then end 15
	case else
		end 16
	end select

	end 42

end if

dim as string copydir = exepath( ) + "\exec path spaces.tmp"
dim as string copyexe = copydir + "\" + COPY_NAME

mkdir( copydir )
ASSERT( filecopy( exe, copyexe ) = 0 )

setenviron( "FB_TEST_EXEC_PATH_SPACES=args" )
dim as long exec_args = exec( copyexe, "one ""two three"" four" )

setenviron( "FB_TEST_EXEC_PATH_SPACES=noargs" )
dim as long exec_noargs = exec( copyexe, "" )
dim as long chain_noargs = chain( copyexe )

kill( copyexe )
rmdir( copydir )

ASSERT( exec_args = 42 )
ASSERT( exec_noargs = 42 )
ASSERT( chain_noargs = 42 )

#endif
