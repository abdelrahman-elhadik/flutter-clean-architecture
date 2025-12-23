import http from 'http';

http.get('http://localhost:3000/api/products', (res) => {
    let data = '';
    res.on('data', (chunk) => data += chunk);
    res.on('end', () => {
        const products = JSON.parse(data);
        console.log('Total Products:', products.length);
        console.log('Popular Products:', products.filter(p => p.isPopular).map(p => p.title));
    });
}).on('error', (err) => {
    console.error('Error:', err.message);
});
