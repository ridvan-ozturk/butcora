import 'package:hive_ce/hive_ce.dart';

import '../models/account.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/enums.dart';
import '../models/savings_goal.dart';
import '../models/subscription.dart';
import '../models/transaction.dart';
import '../models/user_settings.dart';
import '../models/wish_item.dart';

// Adapter'lar `dart run build_runner build` ile üretilir.
// Tip ID'leri hive_adapters.g.yaml'da sabitlenir; o dosyayı silme.
@GenerateAdapters([
  AdapterSpec<AccountType>(),
  AdapterSpec<TransactionType>(),
  AdapterSpec<Mood>(),
  AdapterSpec<BillingCycle>(),
  AdapterSpec<Account>(),
  AdapterSpec<Category>(),
  AdapterSpec<Transaction>(),
  AdapterSpec<Budget>(),
  AdapterSpec<Subscription>(),
  AdapterSpec<SavingsGoal>(),
  AdapterSpec<UserSettings>(),
  AdapterSpec<WishStatus>(),
  AdapterSpec<WishItem>(),
  AdapterSpec<RegretAnswer>(),
])
part 'hive_adapters.g.dart';
