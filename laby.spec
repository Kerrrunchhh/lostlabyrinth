%define name    laby
%define version 5.3.1
%define release 0

Name:           %{name}
Summary:      Lost Labyrinth is a so-called "roguelike" roleplaying computer game
Summary(de):  Lost Labyrinth ist ein sogenanntes "roguelike"-Computerspiel
Summary(es):  Lost Labyrinth es un Juego para computadoras parecido al viejo "Roque"
Summary(hu):  Lost Labyrinth egy úgynevezett "rogue-szerü" számítógépes szerepjáték
Summary(no):  Lost Labyrinth er en såkalt "roguelike" rollespill
License:      Commercial
Group:          Amusements/Games/Other
URL:            http://www.lostlabyrinth.com/
Version:        %{version}
Release:        %{release}

Source0:        %{name}_%{version}.tar.gz

Packager:       Markus <markus.dobele@gmail.com>
BuildRoot:      /var/tmp/%{name}-%{version}-%{release}
Autoreqprov:    On

%description
Lost Labyrinth is a so-called "roguelike" roleplaying computer game. Lost
Labyrinth has the following features:

* relatively short gameplay (about 10-40 minutes)
* very high replayability; nearly everything in the game is randomly generated
* a lot of options during the character generation; each character
type requires another strategy to survive
* Multiplayer games on the same machine (up to 4 players)
* "Zelda"-like graphics, sound and animation; smooth scrolling of game screen

%description -l de
Lost Labyrinth ist ein sogenanntes "roguelike"-Computerspiel. Lost Labyrinth
bietet (im Vergleich zu ähnlichen Spielen) folgende Features:

* sehr kurze Spieldauer (ca. 10-40 Minuten)
* sehr hoher "Replayability"-Faktor; das Labyrinth wird komplett
zufallsgeneriert
* enorm große Anzahl an Charakteroptionen bei der Erschaffung; jeder Charakter
benötigt eine andere Spieltaktik
* Spiele mit mehreren Spielern an derselben Maschine (bis zu vier Spieler)
* "Zelda"-Ã¤hnliche Grafik, Sound & Animationen; weiches Scrolling

%description -l es
Lost Labyrinth es un Juego para computadoras parecido como el viejo "Roque". Lost Labyrinth
in cambia tiene esos nuevos funciones:

* dura muy poco tiempo (normalmente 10-40 Minutos)
* el Labirinto es creado totalmente de casualidad
* muchas opciones para crear su personaje; cada personaje necesita una propia estrategia
* juegos con maximo 4 jugadores en la misma maquina 
* Graficas como "zelda", Sonido & Animaciones; suave Scrolling

%description -l hu
Lost Labyrinth egy úgynevezett "rogue-szerü" számítógépes szerepjáték. A Lost
Labyrinth a következö tulajdonságokkal rendelkezik:

* viszonlag rövid játékidö (körülbelül 10-40 perc)
* nagyon magas újrajátszhatóság; a játékban szinte minden véletlenszerüen generált
* rengeteg opció a karakter alkotásánál; minden karaktertípus más stratégiát igényel a túléléshez
* Többjátékos üzemmód azonos számítógépen (legfeljebb 4 játékosig)
* "Zelda"-szerü grafika, hangzás és animáció; a játékképernyö finom görgetése

%description -l no
Lost Labyrinth ("Den Fortapte Labyrint") er et såkalt "roguelike" rollespill. Lost Labyrinth har
følgende funksjoner:

* relativt kort spilletid (rundt 10-40 minutter)
* Meget høy gjenspillbarhet, nesten alt i spillet er tilfeldig generert
* Mange alternativer i løpet av karakter generasjon; hver figurtype
krever en annen strategi for å overleve
* Flerspiller på samme maskin (opptil 4 spillere)
* "Zelda"-lignende grafikk, lyd og animasjon, jevn rulling av spillskjermen

%prep
rm -rf $RPM_BUILD_ROOT

%setup -n %{name}_%{version}

%build
%install
[ "$RPM_BUILD_ROOT" != "/" ] && [ -d $RPM_BUILD_ROOT ] && rm -rf $RPM_BUILD_ROOT;
mkdir -p "$RPM_BUILD_ROOT"/usr/games/%{name}
cp -r ./* "$RPM_BUILD_ROOT"/usr/games/%{name}

%post
cat << EOF > /usr/bin/laby
#!/bin/sh
cd /usr/games/%{name}
./laby
EOF

cat << EOF > /usr/share/applications/laby.desktop
[Desktop Entry]
Encoding=UTF-8
Name=LostLabyrinth
GenericName=LostLabyrinth
GenericName[de]=LostLabyrinth
GenericName[hu]=LostLabyrinth
Comment=Laby Rulez!
Exec=/usr/games/%{name}/laby
Icon=/usr/games/%{name}/laby-extended.xpm
Type=Application
Categories=Application;Game;RolePlaying;
EOF


chmod 755 /usr/bin/laby

%clean
[ "$RPM_BUILD_ROOT" != "/" ] && [ -d $RPM_BUILD_ROOT ] && rm -rf $RPM_BUILD_ROOT;

%files
%defattr(-, root, root)
/usr/games/%{name}/*

%changelog
* Mon Aug 15 2005 drcux <drcux@freenet.de>
First Build
