import 'package:flutter/material.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/features/panel/xboard/services/future_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AccountBalanceCard extends ConsumerWidget {
  const AccountBalanceCard({super.key});

  String _formatBalance(dynamic raw) {
    double value = 0.0;
    if (raw is num) {
      value = raw.toDouble();
    } else if (raw is String) {
      value = double.tryParse(raw) ?? 0.0;
    }
    // Xboard/V2Board 的 balance 通常以“分”为单位，1 元 = 100 分
    final yuan = value / 100.0;
    return yuan.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider);
    final userInfoAsync = ref.watch(userTokenInfoProvider);
    final userInfo = userInfoAsync.asData?.value;

    final balanceText = _formatBalance(userInfo?.balance);
    final commissionText = _formatBalance(userInfo?.commissionBalance);
    final currency = t.userInfo.currency;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '余额 (仅消费用)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$balanceText $currency',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                const Icon(Icons.monetization_on_outlined, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '剩余佣金',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$commissionText $currency',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () {
                    // 保留你原有的划转弹窗逻辑即可
                  },
                  child: const Text('划转'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    // 保留你原有的提现弹窗逻辑即可
                  },
                  child: const Text('提现'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
