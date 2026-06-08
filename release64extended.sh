#!/bin/bash

#DO_VERBOSE="-v"
DO_VERBOSE=""

LABY_VERSION=`grep \#PROGRAMVERSION  pb/constants.pbi | awk '{ print $3 }' | sed "s/\"//"g`


TESTDATE=$(date +%d.%m.%Y)
echo "actual date: " $TESTDATE
TEST=`grep $TESTDATE pb/constants.pbi`
if [ -z "$TEST" ]
then
  echo "update the date (in constants.pbi)!"
  #exit 1
fi

TEST=`grep -i "true" pb/testswitches.pbi`
if [ "$TEST" ]
then
  echo "all testswitches have to be off!"
  exit 1
fi

TEST=`grep "logging_level *= *3" pb/settings.txt`  
if [ -z "$TEST" ]
then
  echo "log level need to be INFO!"      
  exit 1
fi
    
TEST=`grep "video = 0" pb/settings.txt`
if [ -z "$TEST" ]
then
  echo "must be windowed mode"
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

#TEST=`grep "stepcounter = 0" pb/settings.txt`
#if [ -z "$TEST" ]
#then
#        echo "stepcounter has to be 0!"
#        exit 1
#fi

#TEST=`grep "stepred = 0" pb/settings.txt`
#if [ -z "$TEST" ]
#then
#        echo "stepred has to be 0!"
#        exit 1
#fi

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
pbcompiler -l -dc -u  -o EXTENDED_VERSION=1 -e laby laby.pb

echo "re-calculating checksum file"
pbcompiler -l -u -o EXTENDED_VERSION=1 -o ONLY_CHECKSUM=1 -e checksum laby.pb
./checksum
reset
echo -e "\x1b[93m"

cd ..

echo "packing graphics using purebasic"
cd pb/Tools
pbcompiler PackerGraphics.pb -e PackerGraphics
./PackerGraphics
cd ../..


FILES_BIN="laby highscores.dat checksum-extended.dat settings.txt laby-extended.xpm graphics.zip music music-extended sounds licences monsters monsters-extended monsters-bosses readme maps books languages"
cp debian-extended/rules_zip debian-extended/rules

if [ -z "$LABY_VERSION" ]
then
  echo "No version given as parameter! Exiting..."
  exit 1
fi
LABY_DIR="pb"
LABY_DIR_BIN="laby_${LABY_VERSION}"
LABY_DIR_SRC="laby_source_${LABY_VERSION}"
LABY_RELEASE_BIN="${LABY_DIR_BIN}.tar.gz"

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

#echo -n "*** Creating folder $LABY_DIR_BIN/tiles"
#mkdir -p $LABY_DIR_BIN/tiles
#if [ $? -ne 0 ]
#then
#  echo ", failed."
#  echo "Something went wrong! Exiting..."
#  exit 1
#else
#  echo ", done."
#fi

#echo -n "*** Creating folder $LABY_DIR_BIN/tiles/book"
#mkdir -p $LABY_DIR_BIN/tiles/book
#if [ $? -ne 0 ]
#then
#  echo ", failed."
#  echo "Something went wrong! Exiting..."
#  exit 1
#else
#  echo ", done."
#fi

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
cp $LABY_RELEASE_BIN /usr/src/rpm/SOURCES/
rpmbuild -ba laby.spec

echo "*** Move rpm in userdirectory ***"
cp ~/rpmbuild/RPMS/*/*.rpm .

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
cd ..
mkdir laby_extended_$LABY_VERSION
mv lostlabyrinth_$LABY_VERSION-0ubuntu1_*.deb laby_extended_$LABY_VERSION/lostlabyrinth_${LABY_VERSION}_x64.deb
mv laby_$LABY_VERSION.tar.gz laby_extended_$LABY_VERSION/lostlabyrinth_${LABY_VERSION}_x64.tar.gz
mv laby-$LABY_VERSION*.rpm laby_extended_$LABY_VERSION/lostlabyrinth_${LABY_VERSION}_x64.rpm

tar cvf 64bit.tar laby_normal_$LABY_VERSION laby_extended_$LABY_VERSION

echo "done!"
echo

exit 0


; IDE Options = PureBasic 4.60 (Windows - x86)
; CursorPosition = 78
; FirstLine = 60
; EnableXP