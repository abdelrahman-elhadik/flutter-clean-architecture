import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shop_app/constants.dart';
import 'package:shop_app/size_config.dart';

class HelpCenterScreen extends StatelessWidget {
  static String routeName = "/help_center";

  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help Center"),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(getProportionateScreenWidth(20)),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? kPrimaryColor.withOpacity(0.05)
                    : Colors.white.withOpacity(0.05),
              ),
              child: Column(
                children: [
                  Text(
                    "How can we help you?",
                    style: TextStyle(
                      fontSize: getProportionateScreenWidth(22),
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.black
                          : Colors.white,
                    ),
                  ),
                  SizedBox(height: getProportionateScreenWidth(20)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: getProportionateScreenWidth(20),
                      vertical: getProportionateScreenWidth(2),
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 4),
                          blurRadius: 10,
                          color: Colors.black.withOpacity(0.05),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        hintText: "Search for topics...",
                        prefixIcon: const Icon(Icons.search),
                        hintStyle: TextStyle(
                          color: Theme.of(context).brightness == Brightness.light
                              ? kTextColor
                              : Colors.white38,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(getProportionateScreenWidth(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(title: "Top Questions"),
                  SizedBox(height: getProportionateScreenWidth(15)),
                  const HelpItem(
                    title: "How to track my order?",
                    description:
                        "You can track your order in the 'My Account' section under 'Orders'.",
                  ),
                  const HelpItem(
                    title: "How to return a product?",
                    description:
                        "We offer a 30-day return policy. Please check our returns page for more details.",
                  ),
                  const HelpItem(
                    title: "Payment methods available",
                    description:
                        "We accept all major credit cards, PayPal, and Apple Pay.",
                  ),
                  const HelpItem(
                    title: "Is there a shipping fee?",
                    description:
                        "Free shipping for orders over \$100. Otherwise, a flat rate applies.",
                  ),
                  SizedBox(height: getProportionateScreenWidth(30)),
                  const SectionTitle(title: "Contact Us"),
                  SizedBox(height: getProportionateScreenWidth(15)),
                  Row(
                    children: [
                      ContactCard(
                        icon: "assets/icons/Chat bubble Icon.svg",
                        title: "Live Chat",
                        press: () {},
                      ),
                      SizedBox(width: getProportionateScreenWidth(20)),
                      ContactCard(
                        icon: "assets/icons/Mail.svg",
                        title: "Email Us",
                        press: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: getProportionateScreenWidth(18),
        fontWeight: FontWeight.bold,
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.black
            : Colors.white,
      ),
    );
  }
}

class HelpItem extends StatelessWidget {
  final String title, description;

  const HelpItem({super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: getProportionateScreenWidth(15)),
      padding: EdgeInsets.all(getProportionateScreenWidth(15)),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFFEFEFEF)
              : Colors.white10,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            title,
            style: TextStyle(
              fontSize: getProportionateScreenWidth(14),
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                description,
                style: const TextStyle(color: kSecondaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactCard extends StatelessWidget {
  final String icon, title;
  final VoidCallback press;

  const ContactCard({
    super.key,
    required this.icon,
    required this.title,
    required this.press,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: press,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: getProportionateScreenWidth(20)),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.light
                  ? const Color(0xFFEFEFEF)
                  : Colors.white10,
            ),
          ),
          child: Column(
            children: [
              SvgPicture.asset(
                icon,
                height: getProportionateScreenWidth(30),
                colorFilter: ColorFilter.mode(
                  kPrimaryColor,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(height: getProportionateScreenWidth(10)),
              Text(
                title,
                style: TextStyle(
                  fontSize: getProportionateScreenWidth(14),
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
