import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/quote_viewmodel.dart';
import '../theme/app_theme.dart';
import '../models/quote.dart';
import 'settings_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<QuoteViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = viewModel.isDarkMode;

    if (viewModel.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (viewModel.errorMessage.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            viewModel.errorMessage,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    // Determine layout based on screen width
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.terminal, color: colorScheme.primary, size: 24),
            const SizedBox(width: 10),
            Text(
              'DevQuote CLI & Web',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => viewModel.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsView()),
              );
            },
            tooltip: 'Notifications & Settings',
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.6, -0.6),
              radius: 1.2,
              colors: isDark
                  ? [
                      colorScheme.primary.withOpacity(0.05),
                      Colors.transparent,
                    ]
                  : [
                      colorScheme.primary.withOpacity(0.02),
                      Colors.transparent,
                    ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildMainQuoteShowcase(context, viewModel),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 4,
                        child: _buildQuotesBrowser(context, viewModel),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildMainQuoteShowcase(context, viewModel),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _buildQuotesBrowser(context, viewModel),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainQuoteShowcase(BuildContext context, QuoteViewModel viewModel) {
    final quote = viewModel.currentQuote ?? viewModel.getQuoteOfTheDay();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = viewModel.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              quote.id == viewModel.getQuoteOfTheDay().id
                  ? '⚡ Quote of the Day'
                  : 'Selected Quote',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.secondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => viewModel.setRandomQuote(),
              icon: const Icon(Icons.shuffle, size: 16),
              label: const Text('Random'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary.withOpacity(0.1),
                foregroundColor: colorScheme.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Glassmorphic Quote Card
        Expanded(
          child: Container(
            decoration: isDark
                ? AppTheme.glassDarkDecoration
                : AppTheme.glassLightDecoration,
            padding: const EdgeInsets.all(28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  size: 48,
                  color: colorScheme.primary.withOpacity(0.4),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quote.quote,
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '— ${quote.author}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 32, thickness: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(quote.category),
                      backgroundColor: colorScheme.primary.withOpacity(0.1),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      labelStyle: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy_rounded),
                          tooltip: 'Copy Quote',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                              text: '"${quote.quote}"\n— ${quote.author} (${quote.category})',
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.check_circle,
                                        color: colorScheme.secondary),
                                    const SizedBox(width: 10),
                                    const Text('Copied quote to clipboard!'),
                                  ],
                                ),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: isDark
                                    ? AppTheme.darkSurface
                                    : AppTheme.lightSurface,
                                elevation: 4,
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.share_rounded),
                          tooltip: 'Share via CLI snippet',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                              text: 'pip install random-dev-quote\ndevquote -d ${quote.id}',
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                    'Copied CLI instruction to clipboard!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuotesBrowser(BuildContext context, QuoteViewModel viewModel) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search bar
        TextField(
          onChanged: (val) => viewModel.setSearchQuery(val),
          decoration: InputDecoration(
            hintText: 'Search dev quotes or authors...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: viewModel.isDarkMode
                ? AppTheme.darkSurface
                : AppTheme.lightSurface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: viewModel.isDarkMode
                    ? AppTheme.darkSurfaceBorder
                    : AppTheme.lightSurfaceBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: viewModel.isDarkMode
                    ? AppTheme.darkSurfaceBorder
                    : AppTheme.lightSurfaceBorder,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Categories list
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: viewModel.categories.length,
            itemBuilder: (context, index) {
              final cat = viewModel.categories[index];
              final isSelected = viewModel.selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      viewModel.setSelectedCategory(cat);
                    }
                  },
                  selectedColor: colorScheme.primary,
                  backgroundColor: viewModel.isDarkMode
                      ? AppTheme.darkSurface
                      : AppTheme.lightSurface,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : viewModel.isDarkMode
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? Colors.transparent
                        : viewModel.isDarkMode
                            ? AppTheme.darkSurfaceBorder
                            : AppTheme.lightSurfaceBorder,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Filtered Quotes List
        Expanded(
          child: viewModel.filteredQuotes.isEmpty
              ? const Center(
                  child: Text('No quotes match your filter criteria.'),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: viewModel.filteredQuotes.length,
                  itemBuilder: (context, index) {
                    final quote = viewModel.filteredQuotes[index];
                    final isCurrent = viewModel.currentQuote?.id == quote.id;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: isCurrent
                          ? colorScheme.primary.withOpacity(0.08)
                          : viewModel.isDarkMode
                              ? AppTheme.darkSurface
                              : AppTheme.lightSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isCurrent
                              ? colorScheme.primary
                              : viewModel.isDarkMode
                                  ? AppTheme.darkSurfaceBorder
                                  : AppTheme.lightSurfaceBorder,
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => viewModel.setDisplayQuote(quote),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        title: Text(
                          quote.quote,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight:
                                isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                quote.author,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: isCurrent
                                      ? colorScheme.primary
                                      : textTheme.bodyMedium?.color,
                                  fontWeight: isCurrent
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              Text(
                                '#${quote.id}',
                                style: TextStyle(
                                  color: colorScheme.primary.withOpacity(0.6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
