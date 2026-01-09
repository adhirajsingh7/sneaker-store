export default function Hero() {
  return (
    <section className="relative min-h-screen flex items-center justify-center overflow-hidden pt-20">
      {/* Background Gradient Effects */}
      <div className="absolute inset-0 bg-background">
        {/* Primary glow */}
        <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-accent-primary/20 rounded-full blur-[128px] animate-pulse-glow" />
        {/* Secondary glow */}
        <div className="absolute bottom-1/4 right-1/4 w-80 h-80 bg-accent-secondary/15 rounded-full blur-[100px] animate-pulse-glow" style={{ animationDelay: "1.5s" }} />
        {/* Tertiary accent */}
        <div className="absolute top-1/2 right-1/3 w-64 h-64 bg-accent-tertiary/10 rounded-full blur-[80px] animate-pulse-glow" style={{ animationDelay: "3s" }} />
      </div>

      {/* Grid pattern overlay */}
      <div
        className="absolute inset-0 opacity-[0.03]"
        style={{
          backgroundImage: `linear-gradient(rgba(255,255,255,0.1) 1px, transparent 1px),
                           linear-gradient(90deg, rgba(255,255,255,0.1) 1px, transparent 1px)`,
          backgroundSize: "60px 60px",
        }}
      />

      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20 md:py-32">
        <div className="grid lg:grid-cols-2 gap-12 lg:gap-8 items-center">
          {/* Text Content */}
          <div className="text-center lg:text-left space-y-8">
            {/* Badge */}
            <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-surface-light border border-border-default">
              <span className="w-2 h-2 bg-accent-tertiary rounded-full animate-pulse" />
              <span className="text-sm font-medium text-text-secondary">New Drop Available</span>
            </div>

            {/* Main Headline */}
            <h1 className="text-5xl sm:text-6xl md:text-7xl lg:text-8xl font-bold tracking-tight">
              <span className="block text-text-primary">STEP INTO</span>
              <span className="block bg-gradient-to-r from-accent-primary via-accent-primary-light to-accent-secondary bg-clip-text text-transparent animate-gradient">
                THE FUTURE
              </span>
            </h1>

            {/* Subheadline */}
            <p className="text-lg md:text-xl text-text-secondary max-w-xl mx-auto lg:mx-0">
              Discover exclusive drops, limited editions, and the hottest sneakers
              from the world&apos;s most iconic brands. Elevate your game.
            </p>

            {/* CTA Buttons */}
            <div className="flex flex-col sm:flex-row gap-4 justify-center lg:justify-start">
              <a
                href="#featured"
                className="group relative inline-flex items-center justify-center px-8 py-4 text-lg font-semibold text-white bg-gradient-to-r from-accent-primary to-accent-primary-light rounded-xl overflow-hidden transition-all duration-300 hover:scale-105 glow-primary"
              >
                <span className="relative z-10">Shop Now</span>
                <div className="absolute inset-0 bg-gradient-to-r from-accent-primary-light to-accent-primary opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
              </a>
              <a
                href="#new-arrivals"
                className="inline-flex items-center justify-center gap-2 px-8 py-4 text-lg font-semibold text-text-primary bg-surface-light border border-border-default rounded-xl transition-all duration-300 hover:bg-surface-elevated hover:border-border-strong"
              >
                <span>View Latest</span>
                <svg
                  className="w-5 h-5 transition-transform duration-300 group-hover:translate-x-1"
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

            {/* Stats */}
            <div className="flex flex-wrap gap-8 justify-center lg:justify-start pt-8 border-t border-border-subtle">
              <div>
                <div className="text-3xl md:text-4xl font-bold text-text-primary">500+</div>
                <div className="text-sm text-text-muted uppercase tracking-wide">Brands</div>
              </div>
              <div>
                <div className="text-3xl md:text-4xl font-bold text-text-primary">50K+</div>
                <div className="text-sm text-text-muted uppercase tracking-wide">Products</div>
              </div>
              <div>
                <div className="text-3xl md:text-4xl font-bold text-text-primary">100%</div>
                <div className="text-sm text-text-muted uppercase tracking-wide">Authentic</div>
              </div>
            </div>
          </div>

          {/* Hero Image / Sneaker Showcase */}
          <div className="relative flex items-center justify-center lg:justify-end">
            {/* Floating sneaker placeholder */}
            <div className="relative">
              {/* Glow behind sneaker */}
              <div className="absolute inset-0 bg-gradient-to-br from-accent-primary/30 to-accent-secondary/20 rounded-full blur-[60px] scale-75" />

              {/* Main sneaker container */}
              <div className="relative w-80 h-80 md:w-96 md:h-96 lg:w-[28rem] lg:h-[28rem] animate-float">
                {/* Sneaker placeholder - geometric representation */}
                <div className="absolute inset-0 flex items-center justify-center">
                  <div className="relative w-full h-full">
                    {/* Sneaker silhouette placeholder */}
                    <div className="absolute inset-8 bg-gradient-to-br from-surface-light to-surface-medium rounded-3xl border border-border-default shadow-2xl flex items-center justify-center overflow-hidden">
                      {/* Inner design elements */}
                      <div className="absolute top-0 left-0 right-0 h-1/2 bg-gradient-to-b from-accent-primary/10 to-transparent" />
                      <div className="text-center p-8">
                        <div className="w-32 h-32 md:w-40 md:h-40 mx-auto mb-4 relative">
                          {/* Stylized sneaker icon */}
                          <svg
                            viewBox="0 0 100 100"
                            className="w-full h-full text-accent-primary"
                            fill="currentColor"
                          >
                            <path d="M85 55c0 5-2 10-5 14l-5 6c-3 3-7 5-12 5H25c-8 0-15-7-15-15v-5c0-4 3-7 7-7h3c2-8 10-13 18-13h22c8 0 15 7 15 15h5c3 0 5 2 5 5v-5z" />
                            <circle cx="30" cy="60" r="8" className="text-surface-dark" fill="currentColor" />
                            <circle cx="70" cy="60" r="8" className="text-surface-dark" fill="currentColor" />
                            <path d="M40 45h20c2 0 4 2 4 4v2c0 2-2 4-4 4H40c-2 0-4-2-4-4v-2c0-2 2-4 4-4z" className="text-accent-secondary" fill="currentColor" opacity="0.5" />
                          </svg>
                        </div>
                        <p className="text-text-muted text-sm uppercase tracking-widest">Limited Edition</p>
                        <p className="text-text-primary text-xl font-bold mt-1">Air Max 2025</p>
                        <p className="text-accent-primary text-lg font-semibold mt-2">$289</p>
                      </div>
                    </div>

                    {/* Decorative elements */}
                    <div className="absolute -top-4 -right-4 w-20 h-20 bg-accent-secondary/20 rounded-full blur-xl animate-pulse-glow" />
                    <div className="absolute -bottom-4 -left-4 w-16 h-16 bg-accent-primary/20 rounded-full blur-xl animate-pulse-glow" style={{ animationDelay: "1s" }} />
                  </div>
                </div>
              </div>

              {/* Floating elements around sneaker */}
              <div className="absolute top-10 -left-10 w-16 h-16 bg-surface-light rounded-xl border border-border-default flex items-center justify-center animate-float-delayed shadow-lg">
                <span className="text-2xl">&#x1F525;</span>
              </div>
              <div className="absolute bottom-20 -right-8 w-14 h-14 bg-surface-light rounded-xl border border-border-default flex items-center justify-center animate-float shadow-lg" style={{ animationDelay: "1s" }}>
                <span className="text-xl">&#x2B50;</span>
              </div>
              <div className="absolute top-1/2 -left-16 w-12 h-12 bg-accent-primary/20 rounded-full flex items-center justify-center animate-float" style={{ animationDelay: "2s" }}>
                <svg className="w-6 h-6 text-accent-primary" fill="currentColor" viewBox="0 0 20 20">
                  <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clipRule="evenodd" />
                </svg>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Scroll indicator */}
      <div className="absolute bottom-8 left-1/2 -translate-x-1/2 flex flex-col items-center gap-2 text-text-muted">
        <span className="text-xs uppercase tracking-widest">Scroll</span>
        <div className="w-6 h-10 border-2 border-border-default rounded-full flex justify-center pt-2">
          <div className="w-1.5 h-3 bg-text-muted rounded-full animate-bounce" />
        </div>
      </div>
    </section>
  );
}
