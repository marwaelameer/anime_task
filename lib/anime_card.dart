
import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';

class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavourite;
  final VoidCallback onFavourite;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavourite,
    required this.onFavourite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildImage(),

                Positioned(
                  top: 2,
                  left: 2,
                  child: IconButton(
                    tooltip: isFavourite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    onPressed: onFavourite,
                    icon: Icon(
                      isFavourite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Colors.red,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),

                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    color: Colors.black54,
                    child: Text(
                      anime.rating,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anime.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),

                const SizedBox(height: 4),

                Text(
                  anime.desc,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (anime.image.isEmpty) {
      return const _ImagePlaceholder();
    }

    return Image.network(
      anime.image,
      fit: BoxFit.cover,

      // إعداد عرض الصور على الويب
      webHtmlElementStrategy:
      WebHtmlElementStrategy.prefer,

      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return const _ImagePlaceholder(
          showLoading: true,
        );
      },

      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image loading error: $error');
        return const _ImagePlaceholder();
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final bool showLoading;

  const _ImagePlaceholder({
    this.showLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: showLoading
            ? const CircularProgressIndicator()
            : const Icon(
          Icons.movie_outlined,
          size: 48,
          color: Colors.grey,
        ),
      ),
    );
  }
}
