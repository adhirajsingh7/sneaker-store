"use client";

interface Product {
  id: number;
  name: string;
  brand: string;
  price: number;
  originalPrice?: number;
  image: string;
  tag?: string;
  tagColor?: "primary" | "secondary" | "tertiary";
}

interface ProductCardProps {
  product: Product;
  index?: number;
}

const tagColors = {
  primary: "bg-accent-primary text-white",
  secondary: "bg-accent-secondary text-surface-dark",
  tertiary: "bg-accent-tertiary text-surface-dark",
};

export default function ProductCard({ product, index = 0 }: ProductCardProps) {
  return (
    <article
      className="group relative bg-surface-medium rounded-2xl border border-border-subtle overflow-hidden transition-all duration-500 hover:border-border-default hover:shadow-2xl hover:shadow-accent-primary/5"
      style={{
        animationDelay: `${index * 100}ms`,
      }}
    >
      {/* Tag */}
      {product.tag && (
        <div
          className={`absolute top-4 left-4 z-10 px-3 py-1 text-xs font-bold uppercase tracking-wider rounded-full ${
            tagColors[product.tagColor || "primary"]
          }`}
        >
          {product.tag}
        </div>
      )}

      {/* Quick Actions */}
      <div className="absolute top-4 right-4 z-10 flex flex-col gap-2 opacity-0 translate-x-4 group-hover:opacity-100 group-hover:translate-x-0 transition-all duration-300">
        <button
          type="button"
          className="w-10 h-10 bg-surface-dark/80 backdrop-blur-sm rounded-full flex items-center justify-center text-text-secondary hover:text-accent-primary hover:bg-surface-dark transition-colors duration-200"
          aria-label="Add to wishlist"
        >
          <svg
            className="w-5 h-5"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
            aria-hidden="true"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"
            />
          </svg>
        </button>
        <button
          type="button"
          className="w-10 h-10 bg-surface-dark/80 backdrop-blur-sm rounded-full flex items-center justify-center text-text-secondary hover:text-accent-primary hover:bg-surface-dark transition-colors duration-200"
          aria-label="Quick view"
        >
          <svg
            className="w-5 h-5"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
            aria-hidden="true"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
            />
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"
            />
          </svg>
        </button>
      </div>

      {/* Image Container */}
      <div className="relative aspect-square bg-gradient-to-br from-surface-light to-surface-medium p-8 overflow-hidden">
        {/* Placeholder sneaker visual */}
        <div className="absolute inset-0 flex items-center justify-center">
          <div className="w-3/4 h-3/4 relative transition-transform duration-500 group-hover:scale-110 group-hover:-rotate-6">
            {/* Stylized sneaker placeholder */}
            <svg
              viewBox="0 0 200 120"
              className="w-full h-full drop-shadow-2xl"
              fill="none"
            >
              {/* Sole */}
              <path
                d="M20 90 Q40 100, 100 100 Q160 100, 180 90 L175 80 Q140 85, 100 85 Q60 85, 25 80 Z"
                className="fill-surface-elevated"
              />
              {/* Midsole with gradient */}
              <path
                d="M25 80 Q60 85, 100 85 Q140 85, 175 80 L170 70 Q140 72, 100 72 Q60 72, 30 70 Z"
                className="fill-text-muted"
              />
              {/* Upper */}
              <path
                d="M30 70 Q60 72, 100 72 Q140 72, 170 70 Q175 50, 160 35 Q130 25, 100 30 Q70 35, 50 50 Q35 60, 30 70"
                className="fill-accent-primary"
              />
              {/* Toe box */}
              <path
                d="M30 70 Q40 65, 60 60 Q80 55, 100 55 Q115 55, 120 60 Q100 65, 80 68 Q50 72, 30 70"
                className="fill-accent-primary-light"
                opacity="0.7"
              />
              {/* Swoosh/stripe detail */}
              <path
                d="M45 55 Q80 45, 140 50 Q155 52, 160 55"
                className="stroke-text-primary"
                strokeWidth="4"
                strokeLinecap="round"
                fill="none"
              />
              {/* Laces area */}
              <ellipse cx="100" cy="40" rx="25" ry="10" className="fill-surface-dark" opacity="0.3" />
              {/* Lace details */}
              <line x1="85" y1="38" x2="95" y2="42" className="stroke-text-secondary" strokeWidth="2" />
              <line x1="105" y1="42" x2="115" y2="38" className="stroke-text-secondary" strokeWidth="2" />
              <line x1="88" y1="44" x2="98" y2="48" className="stroke-text-secondary" strokeWidth="2" />
              <line x1="102" y1="48" x2="112" y2="44" className="stroke-text-secondary" strokeWidth="2" />
            </svg>
          </div>
        </div>

        {/* Hover glow effect */}
        <div className="absolute inset-0 bg-gradient-to-t from-accent-primary/10 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
      </div>

      {/* Content */}
      <div className="p-5">
        {/* Brand */}
        <p className="text-text-muted text-sm font-medium uppercase tracking-wide">
          {product.brand}
        </p>

        {/* Name */}
        <h3 className="text-text-primary text-lg font-semibold mt-1 group-hover:text-accent-primary transition-colors duration-200">
          {product.name}
        </h3>

        {/* Price */}
        <div className="flex items-center gap-3 mt-3">
          <span className="text-text-primary text-xl font-bold">
            ${product.price}
          </span>
          {product.originalPrice && (
            <span className="text-text-muted text-sm line-through">
              ${product.originalPrice}
            </span>
          )}
        </div>

        {/* Add to Cart Button */}
        <button
          type="button"
          className="w-full mt-4 py-3 px-4 bg-surface-light border border-border-default rounded-xl text-text-primary font-medium transition-all duration-300 hover:bg-accent-primary hover:border-accent-primary hover:text-white group-hover:bg-accent-primary group-hover:border-accent-primary group-hover:text-white"
        >
          Add to Cart
        </button>
      </div>
    </article>
  );
}
