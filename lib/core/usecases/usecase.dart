import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

typedef UseCaseWithFailure<Type, Params> = Future<Type> Function(Params params);

class NoParams {
  const NoParams();
}

abstract class UseCaseWithEither<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}
