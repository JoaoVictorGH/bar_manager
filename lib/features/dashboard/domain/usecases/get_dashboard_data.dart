import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';

class GetDashboardDataUseCase implements UseCase<DashboardData, NoParams> {
  final DashboardRepository _repository;

  GetDashboardDataUseCase(this._repository);

  @override
  Future<DashboardData> call(NoParams params) async {
    return _repository.getDashboardData();
  }
}

