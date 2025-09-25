import 'package:flutter/material.dart';
import 'package:infinite_carousel/infinite_carousel.dart';

class CarouselSection extends StatelessWidget {
  final ScrollController slickController;
  final List<Map<String, String>> carousels;

  CarouselSection({required this.slickController, required this.carousels});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 36),
        SizedBox(
          height: 240,
          child: InfiniteCarousel.builder(
            controller: slickController,
            itemBuilder: (context, index, realIndex) =>
                _carouselItem(carousels[index]),
            itemCount: carousels.length,
            itemExtent: 360,
            axisDirection: Axis.horizontal,
            loop: true,
            center: true,
          ),
        ),
        SizedBox(height: 32),
      ],
    );
  }

  Widget _carouselItem(Map<String, String> data) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8),
      width: 360,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          ClipRRect(
            child: Image.asset(
              data['imgPath'] ?? '',
              fit: BoxFit.cover,
              height: 240,
              width: 360,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          Container(
            padding: EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Text(
                    data['title'] ?? '',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 70.0),
                  child: Text(
                    data['value'] ?? '',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}