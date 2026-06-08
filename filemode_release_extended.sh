#!/bin/bash

#DO_VERBOSE="-v"
DO_VERBOSE=""

LABY_VERSION=`grep \#PROGRAMVERSION  pb/constants.pbi | awk '{ print $3 }' | sed "s/\"//"g`

TESTDATE=$(date +%d.%m.%Y)
echo "actual date: " $TESTDATE
TEST=`grep $TESTDATE pb/constants.pbi`
if [ -z "$TEST" ]
then
  echo "update the date in constants.pbi!"
  exit 1
fi

TEST=`grep -i "true" pb/testswitches.pbi`
if [ "$TEST" ]
then
  echo "all testswitches have to be off!"
  exit 1
fi

TEST=`grep "windowed = 0" pb/settings.txt`
if [ "$TEST" ]
then
	echo "fullscreen not allowed!"
	exit 1
fi

#TEST=`grep "EXTENDED_VERSION = #True" pb/constants.pbi`
#if [ -z "$TEST" ]
#then
#   echo "Has to be extended version!"
#   exit 1
#fi

TEST=`grep "sound = 0" pb/settings.txt`
if [ "$TEST" ]
then
	echo "sound is off!"
	exit 1
fi

TEST=`grep "music = 0" pb/settings.txt`
if [ "$TEST" ]
then
	echo "music is off!"
	exit 1
fi

TEST=`grep "video = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "display has to be windowed!"
        exit 1
fi

TEST=`grep "klicking = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "klicking has to be on!"
        exit 1
fi

TEST=`grep "auto-toggle = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "auto-toggle has to be off!"
        exit 1
fi

TEST=`grep "button5 = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "button5 has to be off!"
        exit 1
fi

TEST=`grep "jars = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "jars has to be on!"
        exit 1
fi

TEST=`grep "stepcounter = 5" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "stepcounter has to be 5!"
        exit 1
fi

TEST=`grep "stepred = 3" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "stepred has to be 3!"
        exit 1
fi

TEST=`grep "versioncheck = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "version check has to be on!"
        exit 1
fi

TEST=`grep "hide_checksum_warning = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "hide_checksum_warning has to be off!"
        exit 1
fi

TEST=`grep "upload_error_report = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "upload_error_report = 1 has to be on!"
        exit 1
fi

TEST=`grep "display_book = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "book display has to be on!"
        exit 1
fi

#TEST=`grep "multicore_optimization = 0" pb/settings.txt`
#if [ -z "$TEST" ]
#then
#        echo "multicore_optimization has to be off!"
#        exit 1
#fi

TEST=`grep "save_cpu_cycles = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "save_cpu_cycles has to be off!"
        exit 1
fi

TEST=`grep "show_tutorials = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "tutorials have to be on!"
        exit 1
fi

TEST=`grep "load_modded_maps = 1" pb/settings.txt`
if [ -z "$TEST" ]
then
        echo "modded maps have to be on!"
        exit 1
fi

TEST=`grep "lostlabyrinth ($LABY_VERSION" debian-extended/changelog`
if [ -z "$TEST" ]
then
	echo "debian-extended changelog needs to be changed!"
	exit 1
fi

TEST=`grep "define version $LABY_VERSION" laby.spec`
if [ -z "$TEST" ]
then
	echo "laby.spec needs to be changed!"
	exit 1
fi
echo "compiling laby using purebasic"
cd pb
pbcompiler laby.pb -o EXTENDED_VERSION=1 -dc -ds -l -u -e laby

echo "re-calculating checksum file"
pbcompiler -l -u -o EXTENDED_VERSION=1 -o ONLY_CHECKSUM=1 -e checksum laby.pb
./checksum
reset
echo -e "\x1b[93m"

FILES_GFX=`grep 'Data\.s \"[a-z]' Tools/PackerGraphics.pb | sed "s/\"//g" | awk '{ print "tiles/"$2 }'`
cd ..

#echo "packing graphics using purebasic"
#cd pb/Tools
#pbcompiler PackerGraphics.pb -e PackerGraphics
#./PackerGraphics
#cd ../..

FILES_BIN_WIN="laby-extended.exe highscores.dat checksum-extended.dat settings.txt music music-extended sounds licences monsters monsters-extended monsters-bosses readme maps books languages graphics.zip"

FILES_BIN="laby highscores.dat checksum-extended.dat settings.txt laby-extended.xpm music music-extended sounds licences monsters monsters-extended monsters-bosses readme maps books languages"
FILES_BIN="$FILES_BIN $FILES_GFX"
cp debian-extended/rules_files debian-extended/rules

if [ -z "$LABY_VERSION" ]
then
  echo "No version given as parameter! Exiting..."
  exit 1
fi
LABY_DIR="pb"
LABY_DIR_BIN="laby_${LABY_VERSION}"
LABY_RELEASE_BIN="${LABY_DIR_BIN}.tar.gz"
LABY_RELEASE_SRC="${LABY_DIR_SRC}.tar.gz"
LABY_DIR_WIN="laby_win_${LABY_VERSION}"

if ! [ -d $LABY_DIR ]
then
  echo "Laby directory not found! Exiting..."
  exit 1
fi

if [ -d $LABY_DIR_BIN ]
then
  echo "A folder $LABY_DIR_BIN already exists.."
  echo "To continue means to DELETE its content."
  
  echo "Continue (y/N) ? "
  read cont
  
  if [ "$cont" = "y" -o "$cont" = "Y" ]
  then
    rm -rf $LABY_DIR_BIN
  else
    exit 1
  fi
fi

echo -n "*** Creating folder $LABY_DIR_BIN"
mkdir -p $LABY_DIR_BIN
if [ $? -ne 0 ]
then
  echo ", failed."
  echo "Something went wrong! Exiting..."
  exit 1
else
  echo ", done."
fi

echo -n "*** Creating folder $LABY_DIR_BIN/tiles"
mkdir -p $LABY_DIR_BIN/tiles
if [ $? -ne 0 ]
then
  echo ", failed."
  echo "Something went wrong! Exiting..."
  exit 1
else
  echo ", done."
fi

echo -n "*** Creating folder $LABY_DIR_BIN/tiles/book"
mkdir -p $LABY_DIR_BIN/tiles/book
if [ $? -ne 0 ]
then
  echo ", failed."
  echo "Something went wrong! Exiting..."
  exit 1
else
  echo ", done."
fi

echo "*** Copying files..."
for file_name in $FILES_BIN
do
  cp -R $DO_VERBOSE $LABY_DIR/$file_name $LABY_DIR_BIN/$file_name
  if [ $? -ne 0 ]
  then
    echo "File $file_name missing! Aborting..."
    exit 1
  fi
done

echo "*** Creating tarball $LABY_RELEASE_BIN (for rpm)..."
tar $DO_VERBOSE -czf $LABY_RELEASE_BIN $LABY_DIR_BIN
if [ $? -ne 0 ]
then
  echo "Creating tarball failed! Aborting..."
  exit 1
fi

echo "*** Copying and calling rpmbuild..."
cp -R $LABY_RELEASE_BIN ~/rpmbuild/SOURCES
rpmbuild -ba laby.spec

echo "*** Creating tarball $LABY_RELEASE_BIN (for archive)..."
rm -f $LABY_RELEASE_BIN
tar $DO_VERBOSE -czf $LABY_RELEASE_BIN $LABY_DIR_BIN
if [ $? -ne 0 ]
then
  echo "Creating tarball failed! Aborting..."
  exit 1
fi

echo "*** Renaming folder to lostlabyrinth ***"
rm -rf lostlabyrinth
mv $LABY_DIR_BIN lostlabyrinth

echo "*** Creating deb ***"
cd lostlabyrinth
cp -r ../debian-extended ./debian
debuild -S -uc 
dpkg-buildpackage -rfakeroot

echo "*** Renaming files to upload names ***"
#cd ~/lostlabyrinth
mkdir laby_extended_$LABY_VERSION
mv lostlabyrinth_$LABY_VERSION-0ubuntu1_i386.deb laby_extended_$LABY_VERSION/lostlabyrinth_$LABY_VERSION.deb
mv laby_$LABY_VERSION.tar.gz laby_extended_$LABY_VERSION/lostlabyrinth_$LABY_VERSION.tar.gz
mv ~/rpmbuild/RPMS/*/laby-$LABY_VERSION-0.i386.rpm laby_extended_$LABY_VERSION/lostlabyrinth_$LABY_VERSION.rpm

echo "*** Now we create the windows version ***"
echo "*** First we repack the graphics.pak ***"
cd ~/lostlabyrinth/pb/Tools
wine 'C:\\Program Files\PureBasic\Compilers\PBCompiler.exe' PackerGraphics.pb
echo "*** Then we create the executable ***"
cd ~/lostlabyrinth/pb
wine 'C:\\Program Files\PureBasic\Compilers\PBCompiler.exe' /EXE "laby-extended.exe" /ICON "laby.ico" /LINENUMBERING /DYNAMICCPU /UNICODE laby.pb

echo "*** Create folder for windows release ***"

#if [ -d $LABY_DIR_WIN ]
#then
#  echo "A folder laby_$1 already exists.."
#  echo "To continue means to DELETE its content."
#  
#  echo "Continue (y/N) ? "
#  read cont
#  
#  if [ "$cont" = "y" -o "$cont" = "Y" ]
#  then
    rm -rf $LABY_DIR_WIN
#  else
#    exit 1
#  fi
#fi

mkdir -p $LABY_DIR_WIN

echo "*** Copy files in laby (windows) directory ***"
for file_name in $FILES_BIN_WIN
do
  cp -R $DO_VERBOSE $file_name $LABY_DIR_WIN/
  if [ $? -ne 0 ]
  then
    echo "File $file_name missing! Aborting..."
    exit 1
  fi
done

echo "*** create laby.zip ***"
zip -r lostlabyrinth_$1.zip $LABY_DIR_WIN/

echo "*** Move zip to userdirectory ***"
mv lostlabyrinth_$1.zip ~/lostlabyrinth/laby_extended_$LABY_VERSION

echo "Done!"
echo

exit 0


; IDE Options = PureBasic 4.60 (Windows - x86)
; CursorPosition = 76
; FirstLine = 52
; EnableXP