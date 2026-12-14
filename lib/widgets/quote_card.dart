import 'package:flutter/material.dart';

import '../models/quote.dart';
import '../services/quote_service.dart';
import '../theme/app_theme.dart';

class QuoteCard extends StatefulWidget {
  const QuoteCard({super.key});

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  final _service = QuoteService();
  late Future<Quote> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchRandomQuote();
  }

  void _retry() {
    setState(() => _future = _service.fetchRandomQuote());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: FutureBuilder<Quote>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _LoadingView();
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is QuoteException
                ? error.message
                : 'Something went wrong.';
            return _ErrorView(message: message, onRetry: _retry);
          }
          final quote = snapshot.data;
          if (quote == null || quote.text.isEmpty) {
            return _EmptyView(onRetry: _retry);
          }
          return _QuoteView(quote: quote);
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.wifi_off, color: AppColors.textMuted),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onRetry;
  const _EmptyView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('No quote available right now.'),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}

class _QuoteView extends StatelessWidget {
  final Quote quote;
  const _QuoteView({required this.quote});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.format_quote, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('Daily Motivation', style: textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 10),
        Text(quote.text, style: textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text('— ${quote.author}', style: textTheme.bodySmall),
      ],
    );
  }
}
