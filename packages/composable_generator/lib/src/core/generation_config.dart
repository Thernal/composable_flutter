/// Marker interface for immutable data collected from source annotations.
///
/// Config implementations must contain all information needed for generation.
/// Later stages must not need to query analyzer elements again.
abstract interface class GenerationConfig {}
