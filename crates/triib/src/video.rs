//! Video streams: IEEE 1722's compressed, SDI and raw video, which the
//! network view draws on a map of their own, apart from audio and media
//! clocks.

use atdecc::descriptor::StreamDescriptor;
use atdecc::stream_format::StreamFormat;

/// Whether a stream input or output carries video: its current format is
/// video, or one it can take is, as `is_media_clock` tells a media clock.
pub fn is_video(stream: &StreamDescriptor<'_>) -> bool {
    stream.current_format.is_video() || stream.formats().any(StreamFormat::is_video)
}
