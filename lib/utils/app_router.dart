/**
 * Created by TARUN PAL
 */

class AppRouter {
  static const String deepLinkScheme = 'moviesapp';
  
  static String getDeepLink(int movieId) {
    return '$deepLinkScheme://movie/$movieId';
  }

  static int? parseDeepLink(String? link) {
    if (link == null) return null;
    
    final uri = Uri.tryParse(link);
    if (uri == null) return null;
    
    if (uri.scheme == deepLinkScheme && uri.host == 'movie') {
      final movieId = int.tryParse(uri.pathSegments.first);
      return movieId;
    }
    
    return null;
  }
}

