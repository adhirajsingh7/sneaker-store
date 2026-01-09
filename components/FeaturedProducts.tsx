import ProductCard from "@/components/ProductCard";

const featuredProducts = [
  {
    id: 1,
    name: "Air Max Pulse",
    brand: "Nike",
    price: 189,
    originalPrice: 219,
    image: "/placeholder-shoe-1.jpg",
    tag: "Best Seller",
    tagColor: "primary",
  },
  {
    id: 2,
    name: "Ultraboost 24",
    brand: "Adidas",
    price: 199,
    image: "/placeholder-shoe-2.jpg",
    tag: "New",
    tagColor: "secondary",
  },
  {
    id: 3,
    name: "Retro High OG",
    brand: "Jordan",
    price: 289,
    image: "/placeholder-shoe-3.jpg",
    tag: "Limited",
    tagColor: "tertiary",
  },
  {
    id: 4,
    name: "990v6",
    brand: "New Balance",
    price: 219,
    image: "/placeholder-shoe-4.jpg",
  },
  {
    id: 5,
    name: "Classic Leather",
    brand: "Reebok",
    price: 99,
    originalPrice: 129,
    image: "/placeholder-shoe-5.jpg",
    tag: "Sale",
    tagColor: "primary",
  },
  {
    id: 6,
    name: "Gel-Kayano 30",
    brand: "ASICS",
    price: 179,
    image: "/placeholder-shoe-6.jpg",
    tag: "Popular",
    tagColor: "secondary",
  },
];

export default function FeaturedProducts() {
  return (
    <section id="featured" className="py-20 md:py-32 bg-surface-dark">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Section Header */}
        <div className="flex flex-col md:flex-row md:items-end md:justify-between gap-6 mb-12">
          <div>
            <span className="text-accent-primary text-sm font-semibold uppercase tracking-widest">
              Curated Selection
            </span>
            <h2 className="text-3xl md:text-4xl lg:text-5xl font-bold text-text-primary mt-2">
              Featured Kicks
            </h2>
            <p className="text-text-secondary mt-4 max-w-xl">
              Hand-picked sneakers that define style and performance.
              Discover what&apos;s trending in the sneaker world.
            </p>
          </div>
          <a
            href="/products"
            className="inline-flex items-center gap-2 text-accent-primary hover:text-accent-primary-light transition-colors duration-200 font-medium group"
          >
            View All Products
            <svg
              className="w-5 h-5 transition-transform duration-200 group-hover:translate-x-1"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
              aria-hidden="true"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M17 8l4 4m0 0l-4 4m4-4H3"
              />
            </svg>
          </a>
        </div>

        {/* Products Grid */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 md:gap-8">
          {featuredProducts.map((product, index) => (
            <ProductCard key={product.id} product={product} index={index} />
          ))}
        </div>

        {/* Load More Button */}
        <div className="text-center mt-12">
          <button
            type="button"
            className="inline-flex items-center justify-center px-8 py-4 text-base font-semibold text-text-primary bg-surface-light border border-border-default rounded-xl transition-all duration-300 hover:bg-surface-elevated hover:border-border-strong"
          >
            Load More
          </button>
        </div>
      </div>
    </section>
  );
}
