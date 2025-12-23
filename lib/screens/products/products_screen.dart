import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/components/product_card.dart';
import 'package:shop_app/providers/product_provider.dart';
import '../../../size_config.dart';

class ProductsScreen extends StatelessWidget {
  static String routeName = "/products";

  const ProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            String title = "Products";
            if (provider.selectedCategory != null) {
              title = provider.selectedCategory!;
            } else if (provider.searchQuery != null) {
              title = "Search: ${provider.searchQuery}";
            }
            return Text(title);
          },
        ),
      ),
      body: Body(),
    );
  }
}

class Body extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (productProvider.error != null) {
          return Center(child: Text("Error: ${productProvider.error}"));
        }
        if (productProvider.products.isEmpty) {
          return const Center(child: Text("No products found"));
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: getProportionateScreenWidth(20)),
          child: GridView.builder(
            itemCount: productProvider.products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
            ),
            itemBuilder: (context, index) => ProductCard(
              product: productProvider.products[index],
            ),
          ),
        );
      },
    );
  }
}
