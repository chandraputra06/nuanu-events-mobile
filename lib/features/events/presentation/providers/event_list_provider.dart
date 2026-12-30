import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboard_mobile/core/providers.dart';
import 'package:onboard_mobile/features/events/data/event_repository.dart';
import 'package:onboard_mobile/features/events/data/models/event_model.dart';

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(dioClientProvider).dio),
);

typedef EventFilter = ({String category, EventStatus? status});

final eventFilterProvider = NotifierProvider<EventFilterNotifier, EventFilter>(
  EventFilterNotifier.new,
  isAutoDispose: true,
);

class EventFilterNotifier extends Notifier<EventFilter> {
  @override
  EventFilter build() => (category: '', status: null);

  void setCategory(String category) =>
      state = (category: category.trim(), status: state.status);

  void setStatus(EventStatus? status) =>
      state = (category: state.category, status: status);
}

final eventListProvider = FutureProvider<List<EventModel>>(
  isAutoDispose: true,
  (ref) {
    final filter = ref.watch(eventFilterProvider);
    return ref
        .watch(eventRepositoryProvider)
        .getEvents(category: filter.category, status: filter.status);
  },
);
