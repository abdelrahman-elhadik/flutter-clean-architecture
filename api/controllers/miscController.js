export async function getBanners(req, res) {
  res.json([
    { id: 1, image: 'assets/images/Image Banner 2.png', title: 'Smartphone', description: '18 Brands' },
    { id: 2, image: 'assets/images/Image Banner 3.png', title: 'Fashion', description: '24 Brands' },
    { id: 3, image: 'assets/images/splash_1.png', title: 'Lifestyle', description: '12 Brands' }
  ]);
}
