import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/values/strings.dart';
import '../../domain/repositories/orders_repository.dart';
import 'prescription_state.dart';

/// Loads one pharmacy order's prescription image. The image lives only in
/// this cubit's state — it is medical data, so it's never written to disk.
class PrescriptionCubit extends Cubit<PrescriptionState> {
  final OrdersRepository _repository;

  PrescriptionCubit(this._repository) : super(const PrescriptionLoading());

  Future<void> load(int orderId) async {
    emit(const PrescriptionLoading());
    final result = await _repository.getPrescription(orderId);
    if (isClosed) return;
    emit(
      result.fold(
        (f) => PrescriptionFailed(f.message ?? Strings.somethingWentWrong),
        PrescriptionLoaded.new,
      ),
    );
  }
}
