import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dali/stat/scarppinnnng2/models/Round.dart';
import 'package:dali/stat/scarppinnnng2/models/RoundDetail.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';
import 'package:dali/stat/scarppinnnng2/models/Stage.dart';
import 'package:dali/stat/scarppinnnng2/models/TeamStats.dart';
import 'package:dali/stat/scarppinnnng2/models/player.dart';
import 'package:dali/stat/scarppinnnng2/models/team_statistics.dart';
import 'package:dali/stat/scarppinnnng2/models/SoccerMatch.dart';



import '../models/category.dart';
import '../models/tournaments.dart';
import '../models/season.dart';
import '../models/Match.dart';
import 'package:dali/stat/scarppinnnng2/models/Stage.dart';


class ApiService {
  static const String _baseUrl = 'https://api.uniscore.com/api/v1/football';

  Future<List<Category>> fetchCategories() async {
    try {
      return [
         Category(id: 'international', name: 'International - Nationals'),
Category(id: 'c467w80ow8tp4sj', name: 'Albania'),
Category(id: 'jqcfxzporpuzp9p', name: 'Algeria'),
Category(id: 'jy2us9tow0p3bmq', name: 'Andorra'),
Category(id: 'g38gsxoospth3we', name: 'Angola'),
Category(id: 'jy2us9toxnp3bmq', name: 'Antigua and Barbuda'),
Category(id: 'jz5xx7no23txee9', name: 'Argentina'),
Category(id: 'ym2xwfiovwu669p', name: 'Armenia'),
Category(id: 'm2q3xlrom9p8ag1', name: 'Aruba'),
Category(id: 'jqcfxzpo7puzp9p', name: 'Australia'),
Category(id: 'aa804s03p8tp4sj', name: 'Austria'),
Category(id: 's4luxy1o9wtedsb', name: 'Azerbaijan'),
Category(id: 'g38gsxoolxth3we', name: 'Bahrain'),
Category(id: 'jy2us9to3np3bmq', name: 'Bangladesh'),
Category(id: 'no03wnpo73twd8j', name: 'Barbados'),
Category(id: 'jy2us9tos0p3bmq', name: 'Belarus'),
Category(id: '0q9scs6nppp1anu', name: 'Belgium'),
Category(id: '7au4xbko8et97f7', name: 'Belize'),
Category(id: 'nkb1x23o98ua33u', name: 'Benin'),
Category(id: '2l31xgoovlufuip', name: 'Bermuda'),
Category(id: 'ym2xwfio9yu669p', name: 'Bhutan'),
Category(id: '2es0s3komxppjyr', name: 'Bolivia'),
Category(id: 'h5bhxp8o65t91yb', name: 'Bosnia and Herzegovina'),
Category(id: '7au4xbko95t97f7', name: 'Botswana'),
Category(id: 'no03wnpomjtwd8j', name: 'Brazil'),
Category(id: 's4luxy1o43tedsb', name: 'Brunei'),
Category(id: 's5ofw4ko2pp1anu', name: 'Bulgaria'),
Category(id: 'g38gsxooopth3we', name: 'Burkina Faso'),
Category(id: '2wogs0ko02u7tmm', name: 'Burundi'),
Category(id: '1z88sr5oxxppogm', name: 'Cambodia'),
Category(id: 'h5bhxp8odkt91yb', name: 'Cameroon'),
Category(id: 'bm0nxito1ju9p9u', name: 'Canada'),
Category(id: '7au4xbko52t97f7', name: 'Chile'),
Category(id: 'y3d7s6dorktm560', name: 'China'),
Category(id: '1z88sr5o3zppogm', name: 'Colombia'),
Category(id: 's4luxy1o8otedsb', name: 'Comoros'),
Category(id: 'mfiws1aolouztg4', name: 'Congo'),
Category(id: 'nkb1x23ovvua33u', name: 'Costa Rica'),
Category(id: 'm2q3xlro42p8ag1', name: 'Croatia'),
Category(id: '2wogs0kof2u7tmm', name: 'Cuba'),
Category(id: 's5ofw4ko8gp1anu', name: 'Curacao'),
Category(id: 'o014smco52u2ln0', name: 'Cyprus'),
Category(id: '4w7h4o8gpktm560', name: 'Czech Republic'),
Category(id: 'no03wnposztwd8j', name: 'Democratic Republic of the Congo'),
Category(id: 'g0p78tirpgufuip', name: 'Denmark'),
Category(id: 'jz5xx7no49txee9', name: 'Djibouti'),
Category(id: '2es0s3ko54ppjyr', name: 'Dominica'),
Category(id: 's4luxy1o83tedsb', name: 'Dominican Republic'),
Category(id: '2l31xgoo7gufuip', name: 'Ecuador'),
Category(id: 's4luxy1ogwtedsb', name: 'Egypt'),
Category(id: 'neo1xasogot2eym', name: 'El Salvador'),
Category(id: 'nq8prta4pwtedsb', name: 'England'),
Category(id: 'bm0nxitowju9p9u', name: 'Estonia'),
Category(id: 'bm0nxitovzu9p9u', name: 'Ethiopia'),
Category(id: '87dyw5ro8xpe2xp', name: 'Faroe Islands'),
Category(id: 'jqcfxzpodzuzp9p', name: 'Fiji'),
Category(id: '3m451oofp2u2ln0', name: 'Finland'),
Category(id: 'als40spspjtwd8j', name: 'France'),
Category(id: 's4luxy1ototedsb', name: 'Gabon'),
Category(id: 'ym2xwfiomyu669p', name: 'Gambia'),
Category(id: 'jqcfxzpo9puzp9p', name: 'Georgia'),
Category(id: 'qhd9ut9qp3txee9', name: 'Germany'),
Category(id: '7au4xbkox5t97f7', name: 'Ghana'),
Category(id: 'jz5xx7no86txee9', name: 'Gibraltar'),
Category(id: 'na3huos1pwt1o5r', name: 'Greece'),
Category(id: 'h5bhxp8o7kt91yb', name: 'Grenada'),
Category(id: 'ym2xwfio4wu669p', name: 'Guatemala'),
Category(id: 'mfiws1aomouztg4', name: 'Guyana'),
Category(id: '87dyw5ro2wpe2xp', name: 'Haiti'),
Category(id: 'h5bhxp8om5t91yb', name: 'Honduras'),
Category(id: 'c9dxsq8o72t1o5r', name: 'Hong Kong, China'),
Category(id: 'g38gsxoo1xth3we', name: 'Hungary'),
Category(id: 's4luxy1oewtedsb', name: 'Iceland'),
Category(id: 'h5bhxp8ol5t91yb', name: 'India'),
Category(id: 'nkb1x23ofvua33u', name: 'Indonesia'),
Category(id: '2wogs0korgu7tmm', name: 'Iran'),
Category(id: '2es0s3kovxppjyr', name: 'Iraq'),
Category(id: 'af9fetr1p5t91yb', name: 'Ireland'),
Category(id: '2l31xgoodgufuip', name: 'Israel'),
Category(id: '70asdo2npgu7tmm', name: 'Italy'),
Category(id: 'neo1xaso0kt2eym', name: 'Ivory Coast'),
Category(id: '2l31xgoo14ufuip', name: 'Jamaica'),
Category(id: 'c9dxsq8oswt1o5r', name: 'Japan'),
Category(id: 's5ofw4kodpp1anu', name: 'Jordan'),
Category(id: '2es0s3ko2xppjyr', name: 'Kazakhstan'),
Category(id: '2es0s3ko6jppjyr', name: 'Kenya'),
Category(id: 'm2q3xlros9p8ag1', name: 'Kosovo'),
Category(id: 'o014smco12u2ln0', name: 'Kuwait'),
Category(id: 'c9dxsq8o32t1o5r', name: 'Kyrgyzstan'),
Category(id: 'neo1xasolkt2eym', name: 'Laos'),
Category(id: '2wogs0ko2gu7tmm', name: 'Latvia'),
Category(id: 'c467w80od8tp4sj', name: 'Lebanon'),
Category(id: 'y3d7s6do2jtm560', name: 'Lesotho'),
Category(id: 'jqcfxzpo53uzp9p', name: 'Liberia'),
Category(id: '2wogs0ko6gu7tmm', name: 'Libya'),
Category(id: 'nkb1x23o7jua33u', name: 'Liechtenstein'),
Category(id: 'jz5xx7not3txee9', name: 'Lithuania'),
Category(id: 'c9dxsq8o5wt1o5r', name: 'Luxembourg'),
Category(id: 'ym2xwfio0lu669p', name: 'Macao, China'),
Category(id: '1z88sr5os8ppogm', name: 'Madagascar'),
Category(id: '2es0s3ko9jppjyr', name: 'Malawi'),
Category(id: 'no03wnpofjtwd8j', name: 'Malaysia'),
Category(id: 'jy2us9tovnp3bmq', name: 'Maldives'),
Category(id: 'y3d7s6do9jtm560', name: 'Mali'),
Category(id: 'y3d7s6do1ktm560', name: 'Malta'),
Category(id: 'no03wnpolztwd8j', name: 'Mauritania'),
Category(id: 'm2q3xlro92p8ag1', name: 'Mexico'),
Category(id: 'nkb1x23otvua33u', name: 'Moldova'),
Category(id: 'o014smcoh0u2ln0', name: 'Mongolia'),
Category(id: 'neo1xasosot2eym', name: 'Montenegro'),
Category(id: 'c9dxsq8o0wt1o5r', name: 'Morocco'),
Category(id: '2es0s3kowjppjyr', name: 'Mozambique'),
Category(id: 'g38gsxoo2pth3we', name: 'Myanmar'),
Category(id: 'g38gsxoofpth3we', name: 'Namibia'),
Category(id: 'g38gsxooelth3we', name: 'Nepal'),
Category(id: '9k6u0tnup2p8ag1', name: 'Netherlands'),
Category(id: 'ym2xwfio2wu669p', name: 'New Zealand'),
Category(id: 'bm0nxitoxzu9p9u', name: 'Nicaragua'),
Category(id: 'o014smcoo0u2ln0', name: 'Niger'),
Category(id: 'y3d7s6dooktm560', name: 'Nigeria'),
Category(id: '6zq4ktkwpju9p9u', name: 'Northern Ireland'),
Category(id: '2wogs0koogu7tmm', name: 'North Macedonia'),
Category(id: '59d25ot8pzppogm', name: 'Norway'),
Category(id: '1z88sr5orzppogm', name: 'Oman'),
Category(id: 'o014smcov0u2ln0', name: 'Pakistan'),
Category(id: 'mfiws1aooouztg4', name: 'Palestine'),
Category(id: '2l31xgoo94ufuip', name: 'Panama'),
Category(id: 's5ofw4kospp1anu', name: 'Paraguay'),
Category(id: 'mfiws1ao70uztg4', name: 'Peru'),
Category(id: 'c467w80osytp4sj', name: 'Philippines'),
Category(id: 'bwq6ushlpwu669p', name: 'Poland'),
Category(id: '2e72dozrpxth3we', name: 'Portugal'),
Category(id: 'bm0nxitogvu9p9u', name: 'Puerto Rico'),
Category(id: '7au4xbkoh2t97f7', name: 'Qatar'),
Category(id: '461hvs7upxpe2xp', name: 'Romania'),
Category(id: 'glof8t46pvua33u', name: 'Russia'),
Category(id: 'nkb1x23oe8ua33u', name: 'Rwanda'),
Category(id: '1z88sr5o78ppogm', name: 'Saint Kitts and Nevis'),
Category(id: 'jy2us9to6jp3bmq', name: 'Samoa'),
Category(id: 'neo1xasovkt2eym', name: 'San Marino'),
Category(id: 'neo1xaso22t2eym', name: 'Sao Tome and Principe'),
Category(id: 's4luxy1orwtedsb', name: 'Saudi Arabia'),
Category(id: 'a5ey1tdnp2t97f7', name: 'Scotland'),
Category(id: '1z88sr5o98ppogm', name: 'Senegal'),
Category(id: '1z88sr5o1zppogm', name: 'Serbia'),
Category(id: '87dyw5romepe2xp', name: 'Seychelles'),
Category(id: 'c467w80o5ytp4sj', name: 'Sierra Leone'),
Category(id: 'jz5xx7nom3txee9', name: 'Singapore'),
Category(id: 'jqcfxzpoopuzp9p', name: 'Slovakia'),
Category(id: 'mfiws1aos0uztg4', name: 'Slovenia'),
Category(id: 'y3d7s6dovjtm560', name: 'Solomon Islands'),
Category(id: 'neo1xasorot2eym', name: 'South Africa'),
Category(id: '87dyw5ro3xpe2xp', name: 'South Korea'),
Category(id: '3hc6ro1wp0p3bmq', name: 'Spain'),
Category(id: '87dyw5ro9wpe2xp', name: 'Sri Lanka'),
Category(id: 'jy2us9to7np3bmq', name: 'Sudan'),
Category(id: 'jz5xx7nor6txee9', name: 'Suriname'),
Category(id: '0kjmto3dp0uztg4', name: 'Sweden'),
Category(id: '50iw7o5npxppjyr', name: 'Switzerland'),
Category(id: 's5ofw4ko5gp1anu', name: 'Syria'),
Category(id: 'jz5xx7no96txee9', name: 'Tajikistan'),
Category(id: 'ym2xwfiolyu669p', name: 'Tanzania'),
Category(id: 'mfiws1aoh0uztg4', name: 'Thailand'),
Category(id: 's5ofw4ko9gp1anu', name: 'Togo'),
Category(id: 's4luxy1owotedsb', name: 'Trinidad and Tobago'),
Category(id: '87dyw5rohxpe2xp', name: 'Tunisia'),
Category(id: '7au4xbkor2t97f7', name: 'Turkey'),
Category(id: 'neo1xaso3kt2eym', name: 'Turkmenistan'),
Category(id: 'jqcfxzpo0zuzp9p', name: 'Uganda'),
Category(id: '2lis8tcvpot2eym', name: 'Ukraine'),
Category(id: 'jy2us9to80p3bmq', name: 'United Arab Emirates'),
Category(id: 'g38gsxoowxth3we', name: 'United States'),
Category(id: 'o014smco22u2ln0', name: 'Uruguay'),
Category(id: 'c9dxsq8o82t1o5r', name: 'Uzbekistan'),
Category(id: 'm2q3xlro00p8ag1', name: 'Vanuatu'),
Category(id: 'c467w80o88tp4sj', name: 'Venezuela'),
Category(id: 'bm0nxitodju9p9u', name: 'Vietnam'),
Category(id: 'no03wnpo0jtwd8j', name: 'Wales'),
Category(id: 'm2q3xlroh2p8ag1', name: 'Yemen'),
Category(id: 'c9dxsq8oh2t1o5r', name: 'Zambia'),
Category(id: 'c467w80orytp4sj', name: 'Zimbabwe')


      ];
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<List<Tournament>> fetchTournaments(String categoryId) async {
    final response = await http.get(
      Uri.parse('https://api.uniscore.com/api/v1/football/category/$categoryId/unique-tournaments'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      
      // Properly navigate the nested JSON structure
      if (jsonResponse.containsKey('data') && 
          jsonResponse['data'] is Map &&
          jsonResponse['data'].containsKey('groups') &&
          jsonResponse['data']['groups'] is List &&
          jsonResponse['data']['groups'].isNotEmpty &&
          jsonResponse['data']['groups'][0].containsKey('uniqueTournaments')) {
        
        final tournamentsList = jsonResponse['data']['groups'][0]['uniqueTournaments'] as List;
        return tournamentsList.map((json) => Tournament.fromJson(json)).toList();
      } else {
        throw Exception('Invalid API response structure');
      }
    } else {
      throw Exception('Failed to load tournaments: ${response.statusCode}');
    }
  }

  Future<List<Season>> fetchSeasons(String tournamentId) async {
    final response = await http.get(
      Uri.parse('https://api.uniscore.com/api/v1/football/unique-tournament/$tournamentId/seasons'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') &&
          jsonResponse['data'] is Map &&
          jsonResponse['data'].containsKey('seasons') &&
          jsonResponse['data']['seasons'] is List) {
        
        final seasonsList = jsonResponse['data']['seasons'] as List;
        return seasonsList.map((json) => Season.fromJson(json)).toList();
      } else {
        throw Exception('Invalid seasons API response structure');
      }
    } else {
      throw Exception('Failed to load seasons: ${response.statusCode}');
    }
  }
static Future<List<Round>> fetchRounds(String tournamentId, String seasonId) async {
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/standings/total';
  final response = await http.get(Uri.parse(url));

    print('API response: ${response.body}');


  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);

    if (jsonResponse.containsKey('data') &&
        jsonResponse['data'] is Map &&
        jsonResponse['data'].containsKey('rounds') &&
        jsonResponse['data']['rounds'] is List) {
      
      final List<dynamic> roundsList = jsonResponse['data']['rounds'];
      return roundsList.map((e) => Round.fromJson(e)).toList();
    } else {
      throw Exception('Invalid API response: missing "data.rounds"');
    }
  } else {
    throw Exception('Failed to load rounds: ${response.statusCode}');
  }
}


// services/api_service.dart
Future<List<Standing>> fetchStandings(String tournamentId, String seasonId) async {
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/standings/total';
  
  final response = await http.get(Uri.parse(url));
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final standingsData = data['data']['standings'][0]['rows'] as List;
    return standingsData.map((standing) => Standing.fromJson(standing)).toList();
  } else {
    throw Exception('Failed to load standings');
  }
}


Future<List<Standing>> fetchRoundss(String tournamentId, String seasonId) async {
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/team-of-the-week/rounds';
  
  final response = await http.get(Uri.parse(url));
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final standingsData = data['data']['standings'][0]['rows'] as List;
    return standingsData.map((standing) => Standing.fromJson(standing)).toList();
  } else {
    throw Exception('Failed to load standings');
  } 
}

Future<List<Round>> fetchPreviousRounds(String tournamentId, String seasonId) async {
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/rounds/v2';
  
  final response = await http.get(Uri.parse(url));
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final roundsData = data['data']['rounds'] as List; // Accessing the rounds list
    return roundsData.map((round) => Round.fromJson(round)).toList();
  } else {
    throw Exception('Failed to load standings');
  }
}

 Future<List<SoccerMatch>>  fetchMatchesForRound(
  String tournamentId,
  String seasonId,
  String stageId,
  String roundName,
) async {
  final slug = roundName.toLowerCase().replaceAll(' ', '-');
  final url = 'https://api.uniscore.com/api/v1/football/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/stage/$stageId/events/round/$slug';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final events = data['data']['events'] as List;
    return events.map((event) => SoccerMatch.fromJson(event)).toList();
  } else {
    throw Exception('Failed to load matches for round');
  }
}

Future<List<SoccerMatch>> fetchTeamPerformance(String teamId) async {
  final url = 'https://api2.uniscore.cc/api/v1/team/$teamId/performance';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);

    final matchesData = data['data']['events'] as List<dynamic>;
    final pointsData = Map<String, dynamic>.from(data['data']['points']);

    // Step 1: Parse matches
    final matches = matchesData.map<SoccerMatch>((json) {
      return SoccerMatch.fromJson(json);
    }).toList();

    // Step 2: Attach performancePoints
    final updatedMatches = matches.map((match) {
      final rawPoint = pointsData[match.id];
      final point = rawPoint is num ? rawPoint.toDouble() : double.tryParse(rawPoint.toString()) ?? 0.0;
      return match.copyWith(performancePoints: point);
    }).toList();

    return updatedMatches;
  } else {
    throw Exception('Failed to load team performance: ${response.statusCode}');
  }
}

  // ... existing methods ...

Future<List<Player>> fetchTeamPlayers(String teamId) async {
  final url = 'https://api2.uniscore.cc/api/v1/team/$teamId/players';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final playersData = data['data']['players'] as List;
    
    // Get foreignPlayers and nationalPlayers counts
    final foreignPlayersCount = data['data']['foreignPlayers'] ?? 0;
    final nationalPlayersCount = data['data']['nationalPlayers'] ?? 0;

    // Map players to Player objects
    return playersData.map((player) {
      return Player.fromJson(player['player'], foreignPlayersCount, nationalPlayersCount);
    }).toList();
  } else {
    throw Exception('Failed to load team players');
  }
}


  Future<TeamStats> fetchTeamStats(String teamId) async {
  final response = await http.get(
    Uri.parse('https://api2.uniscore.cc/api/v1/team/$teamId/performance')
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return Future.value(TeamStats.fromJson(data['data'])); // Explicit casting
  } else {
    throw Exception('Failed to load team stats');
  }
}



Future<TeamStatistics?> fetchTeamStatistics(String teamId, String seasonId,  String tournamentId)
   async {
    final url = Uri.parse(
      'https://api2.uniscore.cc/api/v1/team/$teamId/unique-tournament/$tournamentId/season/$seasonId/statistics/overall',
    );

    try {
      
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TeamStatistics.fromJson(data['data']['statistics']);
      } else {
        print('Failed to load statistics. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching statistics: $e');
    }

    return null;
  }

  // Future<List<Player>> fetchPlayers(String teamId) async {
  //   final url = Uri.parse('https://api2.uniscore.cc/api/v1/team/$teamId/players');

  //   try {
  //     final response = await http.get(url);
  //     if (response.statusCode == 200) {
  //       final jsonData = jsonDecode(response.body);
  //       final playersJson = jsonData['data']['players'] as List;
  //       return playersJson.map((e) => Player.fromJson(e)).toList();
  //     } else {
  //       print('Failed to fetch players: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Error fetching players: $e');
  //   }

  //   return [];
  // }


  Future<List<RoundDetail>> fetchRounds2(String tournamentId, String seasonId) async {
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/team-of-the-week/rounds';
  
  final response = await http.get(Uri.parse(url));
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final roundsData = data['data']['rounds'] as List;
    
    return roundsData.map((round) => RoundDetail.fromJson(round)).toList();
  } else {
    throw Exception('Failed to load rounds. Status code: ${response.statusCode}');
  }
}


// Future<List<SoccerMatch>> fetchPMatches(
//     String tournamentId,
//     String seasonId,
//     String stageId,
//     String roundName,
//   ) async {
//     final slug = roundName.toLowerCase().replaceAll(' ', '-');
//     final url = 'https://api.uniscore.com/api/v1/football/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/stage/$stageId/events/round/$slug';

//     final response = await http.get(Uri.parse(url));

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       final events = data['data']['events'] as List;
//       return events.map((event) => SoccerMatch.fromJson(event)).toList();
//     } else {
//       throw Exception('Failed to load matches');
//     }
//   }
   Future<List<SoccerMatch>> fetchMatchesFFPRound(
    String tournamentId,
    String seasonId,
    String stageId,
    String roundName,
  ) async {
    final roundSlug = roundName.toLowerCase().replaceAll(' ', '-');
    final url =
        'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/stage/$stageId/events/round/$roundSlug';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final events = data['data']['events'] as List;
      return events.map((e) => SoccerMatch.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load matches: ${response.statusCode}');
    }
  }





  Future<List<Round>> fetchRoundous(String tournamentId, String seasonId) async {
    final url = 'https://api2.uniscore.cc/api/v1/unique-tournament/$tournamentId/season/$seasonId/rounds/v2';
    print('Fetching rounds from: $url');
    
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Debug print
        print('Rounds API response: $data');
        
        if (data['code'] != null && data['code'] != 3) {
          throw Exception('API error code: ${data['code']}');
        }
        
        final dataObj = data['data'] as Map<String, dynamic>?;
        if (dataObj == null) throw Exception('No data in response');
        
        final currentRound = dataObj['currentRound'] as Map<String, dynamic>?;
        final roundsList = dataObj['rounds'] as List?;
        final stageList = dataObj['stage'] as List?;
        
        if (roundsList == null) throw Exception('No rounds in response');
        
        return roundsList.map((json) {
          final isCurrent = currentRound != null && 
                            currentRound['name'] == json['name'];
          return Round.fromJson(json, isCurrent: isCurrent);
        }).toList();
      } else {
        throw Exception('Failed to load rounds: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching rounds: $e');
      rethrow;
    }
  }

  
  Future<List<SoccerMatch>> fetchMatchessForRound(
  String tournamentId,
  String seasonId,
  String stageId,
  String roundName,
) async {
  final roundSlug = roundName.toLowerCase().replaceAll(' ', '-');
  final url = 'https://api2.uniscore.cc/api/v1/football/unique-tournament/$tournamentId/season/$seasonId/stage/$stageId/events/round/$roundSlug';
  print('Fetching matches from: $url');

  try {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('Matches API response: $data');

      // Handle API error codes properly
      if (data['code'] != null && data['code'] != 3) {
        final errorMsg = data['message'] ?? 'API error code: ${data['code']}';
        throw Exception(errorMsg);
      }

      // Extract events from the correct path
      final events = (data['data']?['events'] as List?) ?? [];
      return events.map((e) => SoccerMatch.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load matches: ${response.statusCode}');
    }
  } catch (e) {
    print('Error fetching matches: $e');
    rethrow;
  }
}

}



