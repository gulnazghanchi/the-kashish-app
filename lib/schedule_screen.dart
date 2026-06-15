import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'constant/app_assets.dart';
import 'movie_detail_screen.dart';

class SubMovie {
  final String title;
  final String id;
  const SubMovie({required this.title, required this.id});
}

enum ProgramCategory {
  featureFilm(Color(0xFF4C75F2)), // Blue
  shortFilm(Color(0xFF4CAF50)), // Green
  documentary(Color(0xFFFFC107)), // Yellow
  panelDiscussion(Color(0xFFFF9800)), // Orange
  specialScreening(Color(0xFFAD46FF)), // Purple
  other(Color(0xFF9E9E9E)); // Grey

  final Color color;
  const ProgramCategory(this.color);
}

class ScheduleItem {
  final String showNumber;
  final String time;
  final String title;
  final String duration;
  final ProgramCategory category;
  final List<SubMovie> subMovies;

  const ScheduleItem({
    required this.showNumber,
    required this.time,
    required this.title,
    required this.duration,
    required this.category,
    this.subMovies = const [],
  });
}

class ScheduleDay {
  final String dayName;
  final String date;
  final List<ScheduleItem> items;

  const ScheduleDay({
    required this.dayName,
    required this.date,
    required this.items,
  });
}

class ScheduleVenue {
  final String name;
  final String shortName;
  final Color headerColor;
  final List<ScheduleDay> days;

  const ScheduleVenue({
    required this.name,
    required this.shortName,
    required this.headerColor,
    required this.days,
  });
}

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const List<ScheduleDay> libertyData = [
    ScheduleDay(
      dayName: 'WED,',
      date: 'June 3rd',
      items: [
        ScheduleItem(
          showNumber: '',
          time: '7:00 -\n9:00 PM',
          title: 'OPENING CEREMONY',
          duration: '',
          category: ProgramCategory.specialScreening,
        ),
        ScheduleItem(
          showNumber: '',
          time: '9:30 - 11:30 PM',
          title: 'OPENING NIGHT FILM\nJIMPA',
          duration: '113 min',
          category: ProgramCategory.specialScreening,
          subMovies: [SubMovie(title: 'JIMPA', id: 'BcjhvLc6GBRWryiGJ9sH')],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'THU,',
      date: 'June 4th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '9:30 - 10:30\nAM',
          title: 'Reflect, Resonate, Rejoice!',
          duration: '(3 Films) 45 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'TWILIGHT LADIES', id: 'KlUFvhY3OsP2MYNdpv7t'),
            SubMovie(title: 'WELCOME TO TOOL SHED', id: 'hB088XLRv9jbNfuns0jS'),
            SubMovie(title: 'PORSHI', id: 'QxhpTSrEcaBVlfmXx1OA'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '10:45 AM\n-12:15 PM',
          title: 'STUDENT SHORTS COMPETITION - 1',
          duration: '(4 Films) 64 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'i DREAM', id: 'w6MUwUOMuGwjNn6jde47'),
            SubMovie(title: 'THE NIGHT OF FIREFLY', id: '1X6QGpBxM0A34etOyBuH'),
            SubMovie(title: 'TEA POWDER', id: '6FzKYLeVPp9wFrezLw4t'),
            SubMovie(title: 'UPON STARVATION', id: 'JqdyufVjkjjUy89W93Ee'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '12:30 -\n2:15 PM',
          title: 'GENDERATION SHORTS',
          duration: '(8 Films) 107 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'PRECIOUS FANTASY', id: 'aCERenfDsk34rSeOuUDJ'),
            SubMovie(title: 'SHOWTIME', id: 'KUBondPmUVm9ERrYrrXi'),
            SubMovie(title: 'A HANDSHAKE LATER', id: 'NYYs53TsjxwN99n3uaAd'),
            SubMovie(title: 'HOLDING YOUR BREATH', id: 'yBxtHCqaKOCUNN18sgdU'),
            SubMovie(title: 'NARMOOK', id: 'Azok6oHzpMLGVSuhdS6i'),
            SubMovie(
              title: 'WHALE 52 - SUITE FOR MAN, BOY, AND WHALE',
              id: 'nCUJY7ApiQZXq8vfRey5',
            ),
            SubMovie(title: 'I HATE HELEN', id: 'Yeqy6WdP1Tea5Zn9zIF8'),
            SubMovie(title: 'SISTER OF MINE', id: 'APKFyB5501SxV2IjBGha'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '2:30 -\n4:15 PM',
          title: 'Country Focus Opening Feature:\nLOVE & REVOLUTION',
          duration: '108 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(title: 'LOVE & REVOLUTION', id: 'PKrjBynTJXTlayWEHnYS'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '4:30 -\n5:30 PM',
          title: 'Panel Discussion\nBEHIND THE CELLULOID, BEYOND THE BINARY',
          duration: '',
          category: ProgramCategory.panelDiscussion,
        ),
        ScheduleItem(
          showNumber: '6th\nSHOW',
          time: '5:45 - 7:00\nPM',
          title: '"A MINUSCULE MINORITY"',
          duration: '63 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'A MINUSCULE MINORITY', id: 'GokcTw4zlF0KijmiX2Wq'),
          ],
        ),
        ScheduleItem(
          showNumber: '7th\nSHOW',
          time: '7:15 -\n9:30 PM',
          title:
              'Special Presentation:\nLSD 2: LOVE, SEX AND BETRAYAL 2\n(LSD 2: Love, Sex Aur Dhokha 2)',
          duration: '120 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(
              title: 'LSD 2: LOVE, SEX AND BETRAYAL 2',
              id: 'mCi8fTjOlRp7yWVpURVq',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '8th\nSHOW',
          time: '9:45 - 11:30\nPM',
          title: 'INSTABOYS',
          duration: '95 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'INSTABOYS', id: 'tJALYTG4cruXqZMlwqmP')],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'FRI,',
      date: 'June 5th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '9:30 - 10:30\nAM',
          title: 'Best of Iris',
          duration: '(3 films) 47 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'BLACKOUT', id: 'C3zixtnvmzZ2ZLQU6G3j'),
            SubMovie(title: 'WITH LOVE, LOTTIE', id: '0XF8Ozrp5CyjwvBTx3R9'),
            SubMovie(title: 'ONE DAY THIS KID', id: 'GNy6FoK5Rzv6TtfrlEIP'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '10:45 AM\n-12:15 PM',
          title: 'WARLA',
          duration: '73 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'WARLA', id: 'cBvBffUk0djCoTwFMk5O')],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '12:30 -\n2:15 PM',
          title: 'Cortos españoles (Spanish Shorts Package)',
          duration: '104 min (6 films)',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'MY PERSONAL U', id: '8coPoPfXpEozhyEV8VQv'),
            SubMovie(title: 'FAIR DANCE', id: 'SiOgefOxDl8SMRrMNSyF'),
            SubMovie(title: 'THEY, WITH AN AXE', id: '1J56lohhrTM89Jt5cH74'),
            SubMovie(title: 'KILLJOTE', id: 'TTMPdwRQW9CihT98FWbz'),
            SubMovie(
              title: 'MAYBE YES OR MAYBE NOT',
              id: 'PSOfNbzVTSk9UvfJxInb',
            ),
            SubMovie(title: 'RANCISCO', id: '6burWJxVXWPqQXsgeErG'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '2:30 -\n4:15 PM',
          title: 'DOCUMENTARY SHORTS COMPETITION',
          duration: '(4 films) 74 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'THANKS BABS!', id: 'h9TrlRFf4z9xooGqbxRh'),
            SubMovie(
              title: 'NEVER STAND DOWN: THE QURAISHI FAMILY',
              id: 'FgIoA0gCusZ0xUWGAEnC',
            ),
            SubMovie(title: 'LIFE OF KAI', id: '457iAuv8U7ScU1TBOidU'),
            SubMovie(
              title: 'THE SAILOR & THE CHEF',
              id: 'tHLmtP1DpK9UU7bxbZzo',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '4:30 -\n5:30 PM',
          title: 'Family Matters!',
          duration: '(5 films) 61 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'HOMECOMING', id: 'M7MbBVUC8CYprBYTop93'),
            SubMovie(
              title: 'SAME TIME NEXT YEAR\?',
              id: 'HwvgRVqOGk6GzcsaTdbP',
            ),
            SubMovie(title: 'PEPPER', id: 'B6hKbTXBRoyvoP3LiNeG'),
            SubMovie(
              title: 'MY BIG FAT GAY WEDDING',
              id: 'hDQ1B7f8osyj1CcXxQZL',
            ),
            SubMovie(title: 'YELLOW BUCKET', id: 'e7bJKOyuucRW6g0PSIsx'),
          ],
        ),
        ScheduleItem(
          showNumber: '6th\nSHOW',
          time: '5:45 - 7:00\nPM',
          title: 'Indian Documentary Centrepiece\nQUEERING INDIA',
          duration: '63 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(title: 'QUEERING INDIA', id: 'PGDtz8ovYR6ufBvyKrXa'),
          ],
        ),
        ScheduleItem(
          showNumber: '7th\nSHOW',
          time: '7:15 -\n9:30 PM',
          title: 'A (DIS)LIKED STORY (Na Aavadti Goshta)',
          duration: '120 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'A (DIS)LIKED STORY', id: 'sJAx6OQQJs9u7laSzWnB'),
          ],
        ),
        ScheduleItem(
          showNumber: '8th\nSHOW',
          time: '9:45 - 11:30\nPM',
          title: 'ASTRONAUT LOVERS',
          duration: '116 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'ASTRONAUT LOVERS', id: 'cQIzItBmsKxE1cg7zn6I'),
          ],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SAT,',
      date: 'June 6th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '9:30 - 10:30\nAM',
          title: 'Tiny Tails',
          duration: '(4 films) 63 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'APRIL', id: '89u0PHcfyJFvJax3EqUD'),
            SubMovie(title: 'MAD DOG', id: 'oxPbe0pR0AFJNtcOSpGZ'),
            SubMovie(title: 'HOW\'S ARCHIE\?', id: 'DutGh3gvGHBkaXu9V9nh'),
            SubMovie(title: 'NIPPLE', id: 'HL00b5bqQPgjxu9hbTgS'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '10:45 AM\n-12:15 PM',
          title: 'OUT LAWS',
          duration: '79 min',
          category: ProgramCategory.documentary,
          subMovies: [SubMovie(title: 'OUT LAWS', id: 'dbcdds22Wi48G8RSI1R8')],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '12:30 -\n2:15 PM',
          title: 'IVAN & HADOUM',
          duration: '101 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'IVAN & HADOUM', id: 'ufLpIBYBPQV1XQHdcCg8'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '2:30 -\n4:15 PM',
          title: 'Indian Masala Mix- 1',
          duration: '(4 films) 79 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'BILLI', id: '1kbA4BJqT23yNoe5na6T'),
            SubMovie(title: 'SHAPE OF A DESIRE', id: 'Tf0EJmLvR28dAQZJ9BdB'),
            SubMovie(title: 'THE RED UMBRELLA', id: 'YOb4e4hRXDodkGQ0z0jt'),
            SubMovie(title: 'GREESHMAANT', id: 'v8oikpBAMhNYtclpSy2L'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '4:30 -\n5:30 PM',
          title:
              'Panel Discussion\nCINEMA, CULTURE & TOURISM :\nTHE SPAIN–INDIA CONNECTION',
          duration: '',
          category: ProgramCategory.panelDiscussion,
        ),
        ScheduleItem(
          showNumber: '6th\nSHOW',
          time: '5:45 - 7:00\nPM',
          title: 'INDIAN NARRATIVE SHORTS COMPETITION- 1',
          duration: '(3 films) 56 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'THIS WAY', id: 'HWxVRJIiRQExf0r82xV5'),
            SubMovie(title: 'THE CRACK', id: 'hCkE2d04TXT3Jjijgm4c'),
            SubMovie(title: 'NISHA', id: 'Ej4wX86cLtUzxvVF63zo'),
          ],
        ),
        ScheduleItem(
          showNumber: '7th\nSHOW',
          time: '7:15 -\n9:30 PM',
          title: 'Indian Narrative Centrepiece\nCACTUS PEARS (Sabar Bonda)',
          duration: '117 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(title: 'CACTUS PEARS', id: 'XbIGXsLAO8TYLdUHgaXD'),
          ],
        ),
        ScheduleItem(
          showNumber: '8th\nSHOW',
          time: '9:45 - 11:30\nPM',
          title: 'ON THE ROAD (En el camino)',
          duration: '93 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'ON THE ROAD', id: 'Mi59GwkarbghPvneZGhi'),
          ],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SUN,',
      date: 'June 7th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '9:30 - 10:30\nAM',
          title: 'Qtoons',
          duration: '(5 films) 41 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'WITHIN', id: '8sZDRoWN2CXzDByETeaE'),
            SubMovie(title: 'CLEANLINESS', id: 'KuprL2uF1gJQowbXm0Jd'),
            SubMovie(
              title: 'THE EATING OF AN ORANGE',
              id: 'ZnStlWpYKcN0pad2HgCg',
            ),
            SubMovie(title: 'FROM MALE AND FEMALE', id: 'pOAnwzDsSzBQTzsG7WVk'),
            SubMovie(title: 'GIGI', id: 'fu8WiHL6EC2gghJI40F0'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '10:45 AM\n-12:15 PM',
          title: 'INTERNATIONAL NARRATIVE SHORTS COMPETITION - 3',
          duration: '(5 films) 86 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'THE PRICK', id: 'Ztkz5NHLXsncwaZQ14DF'),
            SubMovie(title: 'THE DEVIL\'S GARDEN', id: 'crQqsnWqMJWxUNFgEVm2'),
            SubMovie(title: 'KRIZALIT', id: 'pMtSGJCz7zKcKGYctHzy'),
            SubMovie(title: 'THE MOTORCYCLE', id: 'H5YY8byjaFmxeKxgZdfe'),
            SubMovie(title: 'NEVER NEVER NEVER', id: 'OEO5tFPKHsuWJzfUQcdN'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '12:30 -\n2:00 PM',
          title: 'Indian Masala Mix- 2',
          duration: '(3 films) 63 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'CUPBOARD PICKLE', id: 'fjwQeKRgEBPiWJvWpo4J'),
            SubMovie(title: 'THE EXPIRY DATE', id: 'aWKjKTEp6aZviwzNSaAC'),
            SubMovie(title: 'TARA', id: 'skSrscRsW4vEhfSnnz9Y'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '2:45 -\n4:15 PM',
          title: 'INDIAN NARRATIVE SHORTS COMP 2',
          duration: '(3 films) 66 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(
              title: 'HILLS DON’T DANCE ALONE',
              id: '4GVgZrCOkB8eZJ3Oy30m',
            ),
            SubMovie(title: 'SERVED COLD', id: 'GqFMpXOHShnpxfcP3Vnd'),
            SubMovie(title: 'JO\'S TURN!', id: 'A6k2UYQ5a7ocTLcOBlpx'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '4:30 -\n5:30 PM',
          title: 'INDIAN NARRATIVE SHORTS COMP 3\nYour Fragrance',
          duration: '(1 film) 34 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'YOUR FRAGRANCE', id: '6aTeCjh7cePJ8NPUNYWy'),
          ],
        ),
        ScheduleItem(
          showNumber: '6th\nSHOW',
          time: '5:35 -\n7:20 PM',
          title: 'Auditorium Closed for\nAwards Ceremony preparations',
          duration: '',
          category: ProgramCategory.other,
        ),
        ScheduleItem(
          showNumber: '7th\nSHOW',
          time: '7:30 -\n9:30 PM',
          title: 'AWARD CEREMONY',
          duration: '',
          category: ProgramCategory.specialScreening,
        ),
        ScheduleItem(
          showNumber: '8th\nSHOW',
          time: '9:45 - 11:30\nPM',
          title: 'CLOSING FILM -\nMASPALOMAS',
          duration: '115 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(title: 'MASPALOMAS', id: 'fCBlL1XVlSZybqJelGfd'),
          ],
        ),
      ],
    ),
  ];

  static const List<ScheduleDay> allianceData = [
    ScheduleDay(
      dayName: 'THU,',
      date: 'June 4th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'ON THE PATH TO LEO',
          duration: '91 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'ON THE PATH TO LEO', id: 'jSZJGwciQpG0deDB8YlX'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'INTERNATIONAL NARRATIVE SHORTS COMPETITION - 1',
          duration: '(5 films) 102 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'FLIGHT RISK', id: 'iNIcPgxUi6sET1fGySJb'),
            SubMovie(title: 'THE BLAME SILENCE', id: 'tjF7GGIJBKOyXf6fTn8h'),
            SubMovie(
              title: 'CATS CAN TEACH YOU TO DIE ALONE',
              id: 'ATzKh1RWFt7ZkuaigBKB',
            ),
            SubMovie(title: 'MOLLY', id: 'jQ2o8Z1DKKSKM1eMK7tX'),
            SubMovie(title: 'TAXI MOTO', id: 'ilajbrORKU6R0aACUYsE'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: 'STUDENT SHORTS COMPETITION - 2',
          duration: '(3 Films) 55 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'IBU', id: 'WpaWiHDbCEEvKoEu156d'),
            SubMovie(title: 'BLUE', id: 'lXhJv6tYFKs2ZJU9vv9G'),
            SubMovie(title: 'DELAY', id: 'C6e4m9Xbb0iRkMNb87mQ'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'South Asian Spectrum\nJAMEELA',
          duration: '93 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'JAMEELA', id: 'GXp7TAO0FHVTfjX550jF')],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title: 'THE CROWD (Jamaat)',
          duration: '70 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'THE CROWD', id: 'jifU9CiMYsymHncjKkiE')],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'FRI,',
      date: 'June 5th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'Programmers\' Picks',
          duration: '89 min (5 films)',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'SLOW DOWN THE FALL', id: 'CXG2NxAM04mSQHMvub8M'),
            SubMovie(
              title: 'ONLY THE DEAD FISH GO WITH THE FLOW',
              id: 'vXUMAIe9fxtm4lueuUtG',
            ),
            SubMovie(title: 'LANDFILL', id: '1eDNPAxOlCpQeRSX4uzQ'),
            SubMovie(title: 'LINGER', id: 'HGVSigjOKDrv6wrEbXx3'),
            SubMovie(title: 'CHICO', id: 'IqZzIk7JdSzdhDLS1OGQ'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'International Documentary Centrepiece\nHEIGHTENED SCRUTINY',
          duration: '89 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'HEIGHTENED SCRUTINY', id: 'cWs1VA8RsmorC7640Md1'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: 'THE LAST FIRST TIME',
          duration: '76 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'THE LAST FIRST TIME', id: 'CakwoGFKH11attJjUFfm'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'Face2Face',
          duration: '(6 films) 89 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'RAMIRO', id: 'r7ytcMiIvJGjAJp0Xb03'),
            SubMovie(
              title: 'ANYWAY, I PISS SITTING DOWN',
              id: 'gQ0kFTYRyhNtkZ2voA2s',
            ),
            SubMovie(title: 'PICKING CREW', id: 'bRpX8Za8XIycPx3pqgSx'),
            SubMovie(
              title: 'SPIDERS ON MY LASHLINE',
              id: '9UPYKSD4ZWEOUE5URU7B',
            ),
            SubMovie(title: 'CHEERS CAMDEN', id: 'ew5V4yhhhgt4kFNduZl0'),
            SubMovie(title: 'SATYR', id: 'NPXIFjgfemkXOT74uL4M'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title: 'BLUE LIGHTS',
          duration: '100 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'BLUE LIGHTS', id: 'uVd6Dy6UrLnXS4o5CVHZ'),
          ],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SAT,',
      date: 'June 6th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'A DEEPER LOVE: THE STORY OF MISS PEPPERMINT',
          duration: '86 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(
              title: 'A DEEPER LOVE: THE STORY OF MISS PEPPERMINT',
              id: '6okWqiPwvJagmiBVRJkT',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'AMANTES',
          duration: '106 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'AMANTES', id: 'B4NWBocvnfFTam7AgCCD')],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: 'Sapphic Snapshots',
          duration: '(4 films) 79 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'DINNER FOR SIX', id: 'ibDdiBNlBGHaTNYOgYf3'),
            SubMovie(
              title: 'WATCHING OVER INFINITY',
              id: 'ilOaWNWu0K4y57OMTMEb',
            ),
            SubMovie(title: 'MAYFLIES', id: 'zFC38z9Yq2T8ffiFY7AY'),
            SubMovie(title: 'UNFURLED', id: 'amdcb2ODo64skrd7ZaQY'),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'Matters of Heart',
          duration: '(6 films) 99 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'MUSES', id: 'BmMEPddwu3h1apYcvxuV'),
            SubMovie(title: 'PAKKA', id: 'N5nVu8RgO031AKqWQVkr'),
            SubMovie(title: 'WITHIN A QUIET BODY', id: 'XDJR8kjARA9FkFddXnEF'),
            SubMovie(title: 'MY AGE NOW', id: 'VLNBvS3jqoaGHri1Yiiy'),
            SubMovie(title: 'MUSE', id: 'rl7a7ismAL7D0N7ES0bP'),
            SubMovie(title: 'HERE', id: 'oAlJRuYs6EIm7Us5cnqO'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title: 'PUCALLPA',
          duration: '105 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'PUCALLPA', id: 'rqOfqEKg7f9T7zvVgsJg')],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SUN,',
      date: 'June 7th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'NIÑXS',
          duration: '83 min',
          category: ProgramCategory.documentary,
          subMovies: [SubMovie(title: 'NINX', id: '8hY2Ejw9LigwRboIhrCw')],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: '<Repeat Screening>\nWARLA',
          duration: '73 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'WARLA', id: 'cBvBffUk0djCoTwFMk5O')],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: '<Repeat Screening>\nDREAMERS',
          duration: '85 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'DREAMERS', id: 'LzarvZpSGl1jbMwHC3Nf')],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'Transome Lives (SFP)',
          duration: '(4 films) 94 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(
              title: 'CAN\'T MAKE A FLOWER GROW BY PULLING ON IT',
              id: 'RWv4lV90KRSU52ooHQZa',
            ),
            SubMovie(title: 'KISS KISS BANG BANG', id: 'BfpwCObvGMidFDx39AQM'),
            SubMovie(title: 'BABLI BY NIGHT', id: 'sesui9B4qgaqeqgSqf4O'),
            SubMovie(title: 'BODY OF OUR OWN', id: 'DeFewUNkVrktvtgdl2MC'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n6:45 PM',
          title: 'EMERGING FILMMAKERS INTERFACE',
          duration: '',
          category: ProgramCategory.panelDiscussion,
        ),
      ],
    ),
  ];

  static const List<ScheduleDay> nationalGalleryData = [
    ScheduleDay(
      dayName: 'THU,',
      date: 'June 4th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'Living, Loving, Positive',
          duration: '(5 films) 70 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(
              title: 'IT WILL ALWAYS END IN THE END',
              id: 'dTiwqnEdgg2RegtwaRuB',
            ),
            SubMovie(title: 'OUT OF SHADOWS', id: 'YOjAUGwfXS3gKvNww23X'),
            SubMovie(title: 'STIGMA', id: 'vd3MPI81hgbbGVTVqPqf'),
            SubMovie(title: 'BOLERO ROJO', id: 'mEjeB7iThWz07vBMRahE'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'Desires & Discoveries',
          duration: '(4 films) 58 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'NO AIR', id: 'ngMJJn7AlbsbT6cP9sYJ'),
            SubMovie(title: 'LAST DAY OF US', id: 'eBgVfbB7ie2AL23NkO50'),
            SubMovie(title: 'WHAT THE SKY FORGOT', id: 'fCUhFQJI0gr7cSW4UzTq'),
            SubMovie(title: 'I AM NOT HER LOVER', id: 'A8EJOgAuH1TClcsAtvDO'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: 'Families We Become',
          duration: '(3 films) 72 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'UNDER THE SAME MOON', id: 'c2VoXGrhVqsgXO29av7X'),
            SubMovie(title: 'I HAVE TWO DAUGHTERS', id: 'Ke7KCTKpDY7IL5eJgt2g'),
            SubMovie(
              title: 'BECAUSE I COULDN\'T STOP FOR DEATH',
              id: 'laGZDo810YIDQyKhnbHf',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'South Asian Spectrum\nGunyo Cholo: The Dress',
          duration: '127 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'THE DRESS', id: 'MBU6ipYinBeWcXD5taou')],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title: 'THE THIRD (Tritya)\n61 min\nwith\nRoses are...\n40 min',
          duration: '',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'THE THIRD', id: 'OjuYOaGxgTzgmieltRbc'),
            SubMovie(title: 'ROSES ARE...', id: 'TRks4btCRjE5x9IQbYKD'),
          ],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'FRI,',
      date: 'June 5th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'WHISPERINGS OF THE MOON',
          duration: '85 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(
              title: 'WHISPERINGS OF THE MOON',
              id: 'pmvMMLhp7jtaH1tpXz6F',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'BARBARA FOREVER',
          duration: '103 min',
          category: ProgramCategory.documentary,
          subMovies: [
            SubMovie(title: 'BARBARA FOREVER', id: 'FnRToe4JseZKhPOjB2Ek'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title:
              'Internatioanl Narrative Centrepiece\nI AM GOING TO MISS YOU (Eu Vou Ter Saudades de Você)',
          duration: '87 min',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(
              title: 'I AM GOING TO MISS YOU',
              id: 'HK7GM0cxj7rgHY6lUKvr',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: '<Repeat Screening>\nGENDERATION SHORTS',
          duration: '107 min (8 Films)',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'PRECIOUS FANTASY', id: 'aCERenfDsk34rSeOuUDJ'),
            SubMovie(title: 'I HATE HELEN', id: 'Yeqy6WdP1Tea5Zn9zIF8'),
            SubMovie(title: 'SHOWTIME', id: 'KUBondPmUVm9ERrYrrXi'),
            SubMovie(title: 'A HANDSHAKE LATER', id: 'NYYs53TsjxwN99n3uaAd'),
            SubMovie(title: 'HOLDING YOUR BREATH', id: 'yBxtHCqaKOCUNN18sgdU'),
            SubMovie(title: 'NARMOOK', id: 'Azok6oHzpMLGVSuhdS6i'),
            SubMovie(title: 'SISTER OF MINE', id: 'APKFyB5501SxV2IjBGha'),
            SubMovie(
              title: 'WHALE 52 - SUITE FOR MAN, BOY, AND WHALE',
              id: 'nCUJY7ApiQZXq8vfRey5',
            ),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title:
              'Beyond the Screen\nPERFORMING THE GODDESS: CHAPAL BHADURI\'S STORY (44 min) +\nDiscussion with Sandip Roy, author (60 min)',
          duration: '',
          category: ProgramCategory.specialScreening,
          subMovies: [
            SubMovie(
              title: 'PERFORMING THE GODDESS: CHAPAL BHADURI\'S STORY',
              id: 'xoIXfu5F60PvMre7ceIE',
            ),
          ],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SAT,',
      date: 'June 6th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'INTERNATIONAL NARRATIVE SHORTS COMPETITION - 2',
          duration: '(4 films) 66 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'BIRTHMARK', id: 'h2Ovu7ZnmfNfjlD0iQ3L'),
            SubMovie(title: 'DREAD', id: '0Il7gksz4SYqHo6UEDHQ'),
            SubMovie(title: 'THE WIND IN ASH', id: 'YunVlVkgN3XZmau6EMz2'),
            SubMovie(title: 'NO CONTEST', id: 'sA7ByGnnMnVwVXDfKBc2'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: 'Queeriosities',
          duration: '(4 films) 79 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'A THING ABOUT KASHEM', id: 'nAgezVNdXPwRPI8h2HgT'),
            SubMovie(title: 'PLEASE BE NORMAL', id: 'VJysuCxldUubwW3ET6dR'),
            SubMovie(
              title: 'STALLION AND A CRYSTAL BALL',
              id: 'QinCVB0nzo9e3esLUcti',
            ),
            SubMovie(title: 'WYD?', id: 'dCoo5uygmtnG0JFjWt3B'),
            SubMovie(title: 'AUTOMAGIC', id: 'X04ReU9zFk0lcJ6GwuhN'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n3:15 PM',
          title: 'FIRESIDE CHAT WITH SHAUNAK SEN',
          duration: '',
          category: ProgramCategory.panelDiscussion,
        ),
        ScheduleItem(
          showNumber: '4th\nSHOW',
          time: '3:30 -\n5:30 PM',
          title: 'South Asian Spectrum\nTHE VOICELESS WATERS (Sililare)',
          duration: '90 min',
          category: ProgramCategory.featureFilm,
          subMovies: [
            SubMovie(title: 'THE VOICELESS WATERS', id: 'g5BRCu2Lg1gqTIJtcFaj'),
          ],
        ),
        ScheduleItem(
          showNumber: '5th\nSHOW',
          time: '5:45 -\n7:30 PM',
          title: 'DREAMERS',
          duration: '85 min',
          category: ProgramCategory.featureFilm,
          subMovies: [SubMovie(title: 'DREAMERS', id: 'LzarvZpSGl1jbMwHC3Nf')],
        ),
      ],
    ),
    ScheduleDay(
      dayName: 'SUN,',
      date: 'June 7th',
      items: [
        ScheduleItem(
          showNumber: '1st\nSHOW',
          time: '10:00 -\n11:30 AM',
          title: 'Endings, Rewritten',
          duration: '(6 films) 89 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'REVENGE', id: 'OYeqkM3EnCCscyC7CWXY'),
            SubMovie(title: 'TOP', id: '9YwtjExhhVw61UQfwDfw'),
            SubMovie(title: 'UNACCEPTABLE', id: 'mBrxnEXslkDkDOqhfHYC'),
            SubMovie(title: 'PRIDE', id: 'SylmUJX6Yfhxxn0G52l3'),
            SubMovie(title: 'FINAL FRAME', id: 'v4cWlBEMuox9aTlc7P67'),
            SubMovie(title: 'NOT CRAZY', id: 'iFAnFagUMGzz8mGdV5Dz'),
          ],
        ),
        ScheduleItem(
          showNumber: '2nd\nSHOW',
          time: '11:45 AM\n-1:30 PM',
          title: '<Repeat Screening>\nQtoons',
          duration: '41 min (5 films)',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'WITHIN', id: '8sZDRoWN2CXzDByETeaE'),
            SubMovie(title: 'CLEANLINESS', id: 'KuprL2uF1gJQowbXm0Jd'),
            SubMovie(title: 'THE EATING OF AN ORANGE', id: 'ZnStlWpYKcN0pad2HgCg'),
            SubMovie(title: 'FROM MALE AND FEMALE', id: 'pOAnwzDsSzBQTzsG7WVk'),
            SubMovie(title: 'GIGI', id: 'fu8WiHL6EC2gghJI40F0'),
          ],
        ),
        ScheduleItem(
          showNumber: '',
          time: '',
          title: 'Tiny Tails',
          duration: '63 min (4 films)',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'APRIL', id: '89u0PHcfyJFvJax3EqUD'),
            SubMovie(title: 'MAD DOG', id: 'oxPbe0pR0AFJNtcOSpGZ'),
            SubMovie(title: 'HOW\'S ARCHIE?', id: 'DutGh3gvGHBkaXu9V9nh'),
            SubMovie(title: 'NIPPLE', id: 'HL00b5bqQPgjxu9hbTgS'),
          ],
        ),
        ScheduleItem(
          showNumber: '3rd\nSHOW',
          time: '1:45 -\n2:30 PM',
          title: '<Repeat Screening>\nReflect, Resonate, Rejoice!',
          duration: '(3 Films) 45 min',
          category: ProgramCategory.shortFilm,
          subMovies: [
            SubMovie(title: 'TWILIGHT LADIES', id: 'KlUFvhY3OsP2MYNdpv7t'),
            SubMovie(title: 'WELCOME TO TOOL SHED', id: 'hB088XLRv9jbNfuns0jS'),
            SubMovie(title: 'PORSHI', id: 'QxhpTSrEcaBVlfmXx1OA'),
          ],
        ),
      ],
    ),
  ];

  static const List<ScheduleVenue> venues = [
    ScheduleVenue(
      name: 'LIBERTY CINEMA',
      shortName: 'Liberty',
      headerColor: Color(0xFF67F6D1),
      days: libertyData,
    ),
    ScheduleVenue(
      name: 'Alliance Française de Bombay',
      shortName: 'Alliance Française',
      headerColor: Color(0xFFFF99CC),
      days: allianceData,
    ),
    ScheduleVenue(
      name: 'NATIONAL GALLERY OF MODERN ART',
      shortName: 'NGMA',
      headerColor: Color(0xFF6ED8FC),
      days: nationalGalleryData,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: venues.length,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Festival Schedule',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: Colors.white.withValues(alpha: 0.2),
              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            tabs: venues.map((v) => Tab(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(v.shortName),
              ),
            )).toList(),
          ),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
            ),
            SafeArea(
              bottom: false,
              child: TabBarView(
                children: venues
                    .map((venue) => _buildVenueSchedule(context, venue))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVenueSchedule(BuildContext context, ScheduleVenue venue) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildHeader(venue),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: venue.days.length,
              separatorBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Divider(
                  color: Colors.white.withOpacity(0.1),
                  thickness: 1,
                ),
              ),
              itemBuilder: (context, index) {
                return _buildScheduleDay(context, venue.days[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ScheduleVenue venue) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'KASHISH Pride Film Festival 2026 – Schedule',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFAD46FF).withOpacity(0.8),
                  const Color(0xFFF6339A).withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF6339A).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              venue.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleDay(BuildContext context, ScheduleDay dayData) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Date Column
          Container(
            width: 70,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            alignment: Alignment.center,
            child: Text(
              '${dayData.dayName}\n${dayData.date}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Right Schedule Items Column
          Expanded(
            child: Column(
              children: dayData.items.map((item) {
                return _buildScheduleItem(context, item);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(BuildContext context, ScheduleItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, right: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Column
          SizedBox(
            width: 75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.showNumber.isNotEmpty)
                  Text(
                    item.showNumber.replaceAll('\n', ' '),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  item.time.replaceAll('\n', ' '),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Detail Box
          Expanded(
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: const Color(0xFF2D263B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: Container(color: item.category.color),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                        if (item.duration.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.duration,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                        if (item.subMovies.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...item.subMovies.map(
                            (movie) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: GestureDetector(
                                onTap: () async {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                  try {
                                    final doc = await FirebaseFirestore.instance
                                        .collection('movies')
                                        .doc(movie.id)
                                        .get();

                                    if (context.mounted) {
                                      Navigator.pop(context); // close dialog
                                      if (doc.exists && doc.data() != null) {
                                        final data = doc.data()!;
                                        data['id'] = doc.id;
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                MovieDetailScreen(
                                                  movieData: data,
                                                ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Movie details not found',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      Navigator.pop(context); // close dialog
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.1),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.movie_creation_outlined,
                                        color: Colors.white70,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          movie.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.white54,
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
