# Diagrams

## 1. Relational model (PostgreSQL)

Four tables. Every fact is stored once; foreign keys link the tables.

```mermaid
erDiagram
    CATEGORY ||--o{ PRODUCT : "has"
    PRODUCT ||--o{ PRODUCT_TAG : "has"
    PRODUCT ||--o{ REVIEW : "has"
    CATEGORY {
        int id PK
        varchar name UK
        varchar description
    }
    PRODUCT {
        int id PK
        varchar name
        numeric price "CHECK >= 0"
        int stock "CHECK >= 0"
        int category_id FK
        jsonb attributes
    }
    PRODUCT_TAG {
        int product_id PK, FK
        varchar tag PK
    }
    REVIEW {
        int id PK
        int product_id FK
        varchar author
        smallint rating "CHECK 1-5"
        varchar comment
    }
```

## 2. Document model (MongoDB)

One document holds the whole product. The category is a reference plus a copy of its name.

```mermaid
flowchart TB
    subgraph products["collection: products (one document = one product)"]
        direction TB
        P["_id: 3<br/>name: 'UltraBook 14 Pro'<br/>price: 5499.00, stock: 4"]
        PC["category: { ref: 2, name: 'Laptops' }<br/>reference + copy of the name"]
        PT["tags: ['bestseller', 'laptop']<br/>array"]
        PA["attributes: { cpu: '8-core', ramGb: 16 }<br/>flexible fields"]
        PR["reviews: [ { author: 'Tinotenda', rating: 5 }, … ]<br/>embedded"]
        P --- PC --- PT --- PA --- PR
    end
    subgraph categories["collection: categories"]
        C["_id: 2<br/>name: 'Laptops'"]
    end
    PC -. "ref (no foreign key)" .-> C
```
