import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/social_keywords.dart';
import '../../../shared/social/social_keywords_loader.dart';

final Provider<SocialKeywordsLoader> socialKeywordsLoaderProvider =
    Provider<SocialKeywordsLoader>((Ref ref) => SocialKeywordsLoader());

final FutureProvider<SocialKeywordsCatalog> socialKeywordsCatalogProvider =
    FutureProvider<SocialKeywordsCatalog>(
      (Ref ref) => ref.watch(socialKeywordsLoaderProvider).load(),
    );
