import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../utils/typedefs.dart';

/// Maps thrown exceptions into [Failure] values for repositories.
abstract final class ResultMapper {
  static Future<Either<Failure, T>> guard<T>(
    Future<T> Function() run,
  ) async {
    try {
      return Right(await run());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } on ParsingException catch (e) {
      return Left(UnexpectedFailure(message: e.message));
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is Exception) {
        return guard(() => Future.error(inner));
      }
      return Left(NetworkFailure(message: e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  static ResultFuture<T> run<T>(Future<T> Function() action) => guard(action);
}
