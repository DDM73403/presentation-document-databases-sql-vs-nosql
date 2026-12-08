// Same example shop as database/postgres/queries.sql, stored as MongoDB documents.
// Run with: mongosh "mongodb://localhost:27017/catalogue" database/mongo/queries.js

db.categories.drop();
db.products.drop();

// ---------- example data ----------
db.categories.insertMany([
  { _id: 1, name: 'Books',      description: 'Technical books' },
  { _id: 2, name: 'Laptops',    description: 'Portable computers' },
  { _id: 3, name: 'Headphones', description: 'Wired and wireless audio' },
  { _id: 4, name: 'Gift Cards', description: 'Category without products' }
]);
db.categories.createIndex({ name: 1 }, { unique: true });

// One document = one whole product: category copy, tags, attributes and reviews inside
db.products.insertMany([
  { _id: 1, name: 'Data Modelling in Practice', price: NumberDecimal('189.00'), stock: 12,
    category: { ref: 1, name: 'Books' }, tags: ['bestseller', 'databases'],
    attributes: { author: 'A. Kowalska', pages: 616 },
    reviews: [ { author: 'Stacy', rating: 5, comment: 'Clear chapters' },
               { author: 'Tinashe', rating: 4, comment: 'Good examples' } ] },
  { _id: 2, name: 'Documents and Collections', price: NumberDecimal('159.90'), stock: 5,
    category: { ref: 1, name: 'Books' }, tags: ['databases', 'nosql'],
    attributes: { author: 'J. Nowak', pages: 514 }, reviews: [] },
  { _id: 3, name: 'UltraBook 14 Pro', price: NumberDecimal('5499.00'), stock: 4,
    category: { ref: 2, name: 'Laptops' }, tags: ['bestseller', 'laptop'],
    attributes: { cpu: '8-core', ramGb: 16 },
    reviews: [ { author: 'Tinotenda', rating: 5, comment: 'Fast and quiet' },
               { author: 'Sean', rating: 3, comment: 'Battery could be better' } ] },
  { _id: 4, name: 'StudentBook 13', price: NumberDecimal('2399.00'), stock: 15,
    category: { ref: 2, name: 'Laptops' }, tags: ['budget', 'laptop'],
    attributes: { cpu: '4-core', ramGb: 8 }, reviews: [] },
  { _id: 5, name: 'QuietWave ANC', price: NumberDecimal('899.00'), stock: 20,
    category: { ref: 3, name: 'Headphones' }, tags: ['audio', 'wireless'],
    attributes: { batteryHours: 30, anc: true },
    reviews: [ { author: 'Privy', rating: 5, comment: 'Perfect for the library' } ] },
  { _id: 6, name: 'StudioRef Wired', price: NumberDecimal('449.00'), stock: 8,
    category: { ref: 3, name: 'Headphones' }, tags: ['audio'],
    attributes: { impedanceOhm: 80 }, reviews: [] }
]);
db.products.createIndex({ tags: 1 });
db.products.createIndex({ 'category.ref': 1 });

// ---------- M1: products with their category name (no JOIN needed) ----------
printjson(db.products.find({}, { _id: 0, name: 1, 'category.name': 1, price: 1 })
  .sort({ 'category.name': 1, name: 1 }).toArray());

// ---------- M2: statistics per category ($lookup = LEFT JOIN) ----------
printjson(db.categories.aggregate([
  { $lookup: { from: 'products', localField: '_id', foreignField: 'category.ref', as: 'items' } },
  { $project: { _id: 0, name: 1,
                products: { $size: '$items' },
                avgPrice: { $round: [{ $avg: '$items.price' }, 2] } } },
  { $sort: { name: 1 } }
]).toArray());

// ---------- M3: products tagged 'bestseller' (array match) ----------
printjson(db.products.find({ tags: 'bestseller' }, { _id: 0, name: 1 }).toArray());

// ---------- M4: average rating per product (reviews are embedded) ----------
printjson(db.products.aggregate([
  { $match: { 'reviews.0': { $exists: true } } },
  { $project: { _id: 0, name: 1, reviews: { $size: '$reviews' },
                avgRating: { $round: [{ $avg: '$reviews.rating' }, 2] } } },
  { $sort: { avgRating: -1 } }
]).toArray());

// ---------- M5: laptops with at least 16 GB RAM (nested field) ----------
printjson(db.products.find({ 'attributes.ramGb': { $gte: 16 } }, { _id: 0, name: 1, 'attributes.ramGb': 1 }).toArray());

// ---------- M6: one document = one atomic update ----------
db.products.updateOne({ _id: 1 },
  { $push: { reviews: { author: 'Renako', rating: 4, comment: 'Useful' } } });
db.products.updateOne({ _id: 1 }, { $pull: { reviews: { author: 'Renako' } } });   // undo
// Changing TWO documents atomically needs a transaction (replica set / Atlas only).

// ---------- M7: what MongoDB checks and what it does not ----------
try {
  db.categories.insertOne({ _id: 99, name: 'Books' });               // duplicate name
} catch (e) {
  print('Rejected by unique index: ' + e.code);                      // 11000
}
db.products.insertOne({ _id: 99, name: 'Bad', price: NumberDecimal('-1'),
                        category: { ref: 777, name: '?' } });        // accepted!
print('Negative price and missing category were accepted: ' + db.products.countDocuments({ _id: 99 }));
db.products.deleteOne({ _id: 99 });


// ---------- M8: rename a category - the copy in every product must be updated too ----------
db.categories.updateOne({ _id: 2 }, { $set: { name: 'Notebooks' } });
db.products.updateMany({ 'category.ref': 2 }, { $set: { 'category.name': 'Notebooks' } });
printjson(db.products.find({ 'category.ref': 2 }, { _id: 0, name: 1, 'category.name': 1 }).toArray());
db.categories.updateOne({ _id: 2 }, { $set: { name: 'Laptops' } });                      // rename back
db.products.updateMany({ 'category.ref': 2 }, { $set: { 'category.name': 'Laptops' } });

// ---------- M9: explain - does MongoDB use the tags index? ----------
printjson(db.products.find({ tags: 'bestseller' }).explain('queryPlanner').queryPlanner.winningPlan);
