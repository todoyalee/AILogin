  import 'package:flutter/foundation.dart';

  class Player {
    final String id;
    final String name;
    final String slug;
    final String position;
    final int shirtNumber;
    final Country country;
    final DateTime dateOfBirth;
    final int foreignPlayers ; 
    final int nationalPlayers ;
      final String teamId;


    Player({
      required this.id,
      required this.name,
      required this.slug,
      required this.position,
      required this.shirtNumber,
      required this.country,
      required this.dateOfBirth,
      required this.foreignPlayers,
      required this.nationalPlayers,
          required this.teamId,

    });

    factory Player.fromJson(Map<String, dynamic> json, foreignPlayersCount, nationalPlayersCount) {
      return Player(
        id: json['id'] ?? '',
        teamId: json['teamId'] ?? '',
        name: json['name'] ?? '',
        slug: json['slug'] ?? '',
        position: json['position'] ?? '',
        shirtNumber: json['shirtNumber'] ?? 0,
        country: Country.fromJson(json['country'] ?? {}),
        dateOfBirth: DateTime.fromMillisecondsSinceEpoch(
          (json['dateOfBirthTimestamp'] ?? 0) * 1000,
        ),
        foreignPlayers: foreignPlayersCount,  // Set the foreignPlayers count
    nationalPlayers: nationalPlayersCount,


      );
    }

    String get positionAbbreviation {
      switch (position) {
        case 'Goalkeeper': return 'GK';
        case 'Defender': return 'DF';
        case 'Midfielder': return 'MF';
        case 'Forward': return 'FW';
        default: return position;
      }
    }
  }

  class Country {
    final String id;
    final String name;

    Country({required this.id, required this.name});

    factory Country.fromJson(Map<String, dynamic> json) {
      return Country(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
      );
    }
  }