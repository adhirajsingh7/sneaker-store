import Link from "next/link";

const featuredProducts = [
  { id: 1, name: "Air Max 90", brand: "Nike", price: 189, image: "🔥", color: "Fire Red" },
  { id: 2, name: "Ultraboost 23", brand: "Adidas", price: 210, image: "⚡", color: "Core Black" },
  { id: 3, name: "Retro 4", brand: "Jordan", price: 225, image: "🏀", color: "Bred" },
  { id: 4, name: "550", brand: "New Balance", price: 175, image: "🌟", color: "White Grey" },
  { id: 5, name: "Dunk Low", brand: "Nike", price: 165, image: "💫", color: "Panda" },
  { id: 6, name: "Forum Low", brand: "Adidas", price: 140, image: "✨", color: "Cloud White" },
];

const brands = [
  { name: "Nike", logo: "✓" },
  { name: "Adidas", logo: "▲" },
  { name: "Jordan", logo: "🏀" },
  { name: "New Balance", logo: "N" },
  { name: "Puma", logo: "🐆" },
  { name: "Converse", logo: "★" },
];

const categories = [
  { name: "Running", icon: "🏃", count: 245 },
  { name: "Basketball", icon: "🏀", count: 189 },
  { name: "Lifestyle", icon: "🔥", count: 312 },
  { name: "Skateboarding", icon: "🛹", count: 98 },
];

export default function Home() {
  return (
    <div className="min-h-screen bg-background">
      {/* Navigation */}
      <nav className="fixed top-0 left-0 right-0 z-50 glass-strong">
        <div className="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between">
          <Link href="/" className="text-2xl font-bold tracking-tighter">
            <span className="text-accent-primary">KICKS</span>
          </Link>
          <div className="hidden md:flex items-center gap-8">
            <Link href="#" className="text-text-secondary hover:text-text-primary transition-colors">New</Link>
            <Link href="#" className="text-text-secondary hover:text-text-primary transition-colors">Men</Link>
            <Link href="#" className="text-text-secondary hover:text-text-primary transition-colors">Women</Link>
            <Link href="#" className="text-text-secondary hover:text-text-primary transition-colors">Brands</Link>
            <Link href="#" className="text-text-secondary hover:text-text-primary transition-colors">Sale</Link>
          </div>
          <div className="flex items-center gap-4">
            <button className="p-2 text-text-secondary hover:text-text-primary transition-colors">
              <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
              </svg>
            </button>
            <button className="p-2 text-text-secondary hover:text-text-primary transition-colors relative">
              <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z" />
              </svg>
              <span className="absolute -top-1 -right-1 w-5 h-5 bg-accent-primary rounded-full text-xs flex items-center justify-center">3</span>
            </button>
          </div>
        </div>
      </nav>

      {/* Hero Section */}
      <section className="relative min-h-screen flex items-center justify-center overflow-hidden pt-20">
        {/* Background Effects */}
        <div className="absolute inset-0 bg-gradient-to-br from-surface-dark via-background to-surface-dark" />
        <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-accent-primary/20 rounded-full blur-3xl animate-pulse-glow" />
        <div className="absolute bottom-1/4 right-1/4 w-80 h-80 bg-accent-secondary/20 rounded-full blur-3xl animate-pulse-glow" style={{ animationDelay: "1.5s" }} />

        <div className="relative z-10 max-w-7xl mx-auto px-6 py-20 grid lg:grid-cols-2 gap-12 items-center">
          <div className="space-y-8">
            <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-surface-light border border-border-subtle">
              <span className="w-2 h-2 bg-accent-tertiary rounded-full animate-pulse" />
              <span className="text-sm text-text-secondary">New Collection 2026</span>
            </div>

            <h1 className="text-5xl md:text-7xl font-bold leading-tight">
              <span className="block">Step Into</span>
              <span className="block text-transparent bg-clip-text bg-gradient-to-r from-accent-primary via-accent-primary-light to-accent-secondary animate-gradient">
                The Future
              </span>
            </h1>

            <p className="text-xl text-text-secondary max-w-lg">
              Discover exclusive drops, limited editions, and the hottest sneakers from the world&apos;s top brands.
            </p>

            <div className="flex flex-wrap gap-4">
              <button className="px-8 py-4 bg-accent-primary hover:bg-accent-primary-light text-white font-semibold rounded-full transition-all hover:scale-105 glow-primary">
                Shop Now
              </button>
              <button className="px-8 py-4 border border-border-strong hover:border-accent-primary text-text-primary font-semibold rounded-full transition-all hover:scale-105">
                View Drops
              </button>
            </div>

            <div className="flex items-center gap-8 pt-4">
              <div>
                <div className="text-3xl font-bold">500+</div>
                <div className="text-text-muted text-sm">Brands</div>
              </div>
              <div className="w-px h-12 bg-border-subtle" />
              <div>
                <div className="text-3xl font-bold">10K+</div>
                <div className="text-text-muted text-sm">Products</div>
              </div>
              <div className="w-px h-12 bg-border-subtle" />
              <div>
                <div className="text-3xl font-bold">50K+</div>
                <div className="text-text-muted text-sm">Happy Customers</div>
              </div>
            </div>
          </div>

          <div className="relative flex justify-center items-center">
            <div className="absolute w-80 h-80 bg-accent-primary/30 rounded-full blur-3xl" />
            <div className="relative text-[200px] animate-float select-none">👟</div>
          </div>
        </div>

        {/* Scroll indicator */}
        <div className="absolute bottom-8 left-1/2 -translate-x-1/2 flex flex-col items-center gap-2">
          <span className="text-text-muted text-sm">Scroll to explore</span>
          <div className="w-6 h-10 border-2 border-border-strong rounded-full flex justify-center pt-2">
            <div className="w-1.5 h-3 bg-accent-primary rounded-full animate-bounce" />
          </div>
        </div>
      </section>

      {/* Brands Section */}
      <section className="py-16 border-y border-border-subtle bg-surface-dark/50">
        <div className="max-w-7xl mx-auto px-6">
          <div className="flex flex-wrap items-center justify-center gap-12 md:gap-20">
            {brands.map((brand) => (
              <div key={brand.name} className="group cursor-pointer">
                <div className="flex items-center gap-3 text-text-muted hover:text-text-primary transition-colors">
                  <span className="text-3xl">{brand.logo}</span>
                  <span className="text-xl font-semibold tracking-wide">{brand.name}</span>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Featured Products */}
      <section className="py-24">
        <div className="max-w-7xl mx-auto px-6">
          <div className="flex items-end justify-between mb-12">
            <div>
              <h2 className="text-4xl font-bold mb-2">Featured Kicks</h2>
              <p className="text-text-secondary">Hand-picked selections for sneakerheads</p>
            </div>
            <Link href="#" className="text-accent-primary hover:text-accent-primary-light transition-colors font-medium">
              View All →
            </Link>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {featuredProducts.map((product) => (
              <div key={product.id} className="group relative bg-surface-medium rounded-2xl overflow-hidden border border-border-subtle hover:border-accent-primary/50 transition-all duration-300">
                <div className="aspect-square bg-gradient-to-br from-surface-light to-surface-dark flex items-center justify-center relative overflow-hidden">
                  <span className="text-8xl group-hover:scale-110 transition-transform duration-500">{product.image}</span>
                  <div className="absolute inset-0 bg-gradient-to-t from-surface-medium via-transparent to-transparent" />
                </div>
                <div className="p-6">
                  <div className="text-sm text-accent-primary font-medium mb-1">{product.brand}</div>
                  <h3 className="text-xl font-semibold mb-1">{product.name}</h3>
                  <p className="text-text-muted text-sm mb-4">{product.color}</p>
                  <div className="flex items-center justify-between">
                    <span className="text-2xl font-bold">${product.price}</span>
                    <button className="p-3 bg-accent-primary hover:bg-accent-primary-light rounded-full transition-colors">
                      <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4v16m8-8H4" />
                      </svg>
                    </button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Categories */}
      <section className="py-24 bg-surface-dark/50">
        <div className="max-w-7xl mx-auto px-6">
          <div className="text-center mb-12">
            <h2 className="text-4xl font-bold mb-2">Shop by Category</h2>
            <p className="text-text-secondary">Find your perfect pair</p>
          </div>

          <div className="grid grid-cols-2 lg:grid-cols-4 gap-6">
            {categories.map((category) => (
              <div key={category.name} className="group relative bg-surface-medium rounded-2xl p-8 border border-border-subtle hover:border-accent-primary/50 cursor-pointer transition-all duration-300 hover:-translate-y-2">
                <div className="text-5xl mb-4">{category.icon}</div>
                <h3 className="text-xl font-semibold mb-1">{category.name}</h3>
                <p className="text-text-muted text-sm">{category.count} Products</p>
                <div className="absolute top-4 right-4 w-10 h-10 rounded-full bg-surface-light flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity">
                  <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 8l4 4m0 0l-4 4m4-4H3" />
                  </svg>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="py-24 relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-r from-accent-primary/20 via-transparent to-accent-secondary/20" />
        <div className="max-w-4xl mx-auto px-6 text-center relative z-10">
          <h2 className="text-4xl md:text-5xl font-bold mb-6">
            Never Miss a Drop
          </h2>
          <p className="text-xl text-text-secondary mb-8 max-w-2xl mx-auto">
            Subscribe to get early access to exclusive releases, special offers, and sneaker news.
          </p>
          <div className="flex flex-col sm:flex-row gap-4 justify-center max-w-md mx-auto">
            <input
              type="email"
              placeholder="Enter your email"
              className="flex-1 px-6 py-4 bg-surface-medium border border-border-subtle rounded-full focus:outline-none focus:border-accent-primary transition-colors"
            />
            <button className="px-8 py-4 bg-accent-primary hover:bg-accent-primary-light text-white font-semibold rounded-full transition-all hover:scale-105">
              Subscribe
            </button>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="py-16 bg-surface-dark border-t border-border-subtle">
        <div className="max-w-7xl mx-auto px-6">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-12 mb-12">
            <div className="col-span-2 md:col-span-1">
              <Link href="/" className="text-2xl font-bold tracking-tighter">
                <span className="text-accent-primary">KICKS</span>
              </Link>
              <p className="text-text-muted mt-4 text-sm">
                Your destination for authentic sneakers and streetwear culture.
              </p>
            </div>
            <div>
              <h4 className="font-semibold mb-4">Shop</h4>
              <ul className="space-y-2 text-text-muted text-sm">
                <li><Link href="#" className="hover:text-text-primary transition-colors">New Arrivals</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Men</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Women</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Sale</Link></li>
              </ul>
            </div>
            <div>
              <h4 className="font-semibold mb-4">Help</h4>
              <ul className="space-y-2 text-text-muted text-sm">
                <li><Link href="#" className="hover:text-text-primary transition-colors">FAQ</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Shipping</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Returns</Link></li>
                <li><Link href="#" className="hover:text-text-primary transition-colors">Contact</Link></li>
              </ul>
            </div>
            <div>
              <h4 className="font-semibold mb-4">Follow Us</h4>
              <div className="flex gap-4">
                <a href="#" className="w-10 h-10 rounded-full bg-surface-light flex items-center justify-center hover:bg-accent-primary transition-colors">
                  <span>𝕏</span>
                </a>
                <a href="#" className="w-10 h-10 rounded-full bg-surface-light flex items-center justify-center hover:bg-accent-primary transition-colors">
                  <span>IG</span>
                </a>
                <a href="#" className="w-10 h-10 rounded-full bg-surface-light flex items-center justify-center hover:bg-accent-primary transition-colors">
                  <span>YT</span>
                </a>
              </div>
            </div>
          </div>
          <div className="pt-8 border-t border-border-subtle text-center text-text-muted text-sm">
            <p>© 2026 KICKS. All rights reserved.</p>
          </div>
        </div>
      </footer>
    </div>
  );
}
