class FlashConnectFilter {
  final String? location;
  final double? distanceRange;
  final bool openToTravel;
  final String? availability;
  final String? dateType;
  final List<String> interests;
  final String? vibe;
  final int? minAge;
  final int? maxAge;
  final String? genderPreference;
  final bool publicPlaceOnly;
  final bool verifiedOnly;
  final String? quickBio;

  FlashConnectFilter({
    this.location,
    this.distanceRange = 10.0,
    this.openToTravel = false,
    this.availability,
    this.dateType,
    this.interests = const [],
    this.vibe,
    this.minAge,
    this.maxAge,
    this.genderPreference,
    this.publicPlaceOnly = true,
    this.verifiedOnly = false,
    this.quickBio,
  });

  FlashConnectFilter copyWith({
    String? location,
    double? distanceRange,
    bool? openToTravel,
    String? availability,
    String? dateType,
    List<String>? interests,
    String? vibe,
    int? minAge,
    int? maxAge,
    String? genderPreference,
    bool? publicPlaceOnly,
    bool? verifiedOnly,
    String? quickBio,
  }) {
    return FlashConnectFilter(
      location: location ?? this.location,
      distanceRange: distanceRange ?? this.distanceRange,
      openToTravel: openToTravel ?? this.openToTravel,
      availability: availability ?? this.availability,
      dateType: dateType ?? this.dateType,
      interests: interests ?? this.interests,
      vibe: vibe ?? this.vibe,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      genderPreference: genderPreference ?? this.genderPreference,
      publicPlaceOnly: publicPlaceOnly ?? this.publicPlaceOnly,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      quickBio: quickBio ?? this.quickBio,
    );
  }
}