//! Video streams: IEEE 1722's compressed and raw video, which the network
//! view draws on a map of their own, apart from audio and media clocks.

use atdecc::descriptor::StreamDescriptor;
use atdecc::stream_format::{FormatKind, StreamFormat};

/// IEEE 1722-2016's AVTP subtypes of video: compressed video, as H.264 and
/// MJPEG come, and raw video.
const CVF: u8 = 0x03;
const RVF: u8 = 0x07;

/// Whether a stream in `format` carries video.
pub fn is_video_format(format: StreamFormat) -> bool {
    matches!(format.kind(), FormatKind::Other { subtype } if subtype == CVF || subtype == RVF)
}

/// Whether a stream input or output carries video: its current format is
/// video, or one it can take is, as `is_media_clock` tells a media clock.
pub fn is_video(stream: &StreamDescriptor<'_>) -> bool {
    is_video_format(stream.current_format) || stream.formats().any(is_video_format)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn compressed_and_raw_video_are_video() {
        // MJPEG at 1920×1080, progressive, and H.264.
        assert!(is_video_format(StreamFormat(0x0302_0080_0001_f087)));
        assert!(is_video_format(StreamFormat(0x0302_0100_0000_0000)));
        assert!(is_video_format(StreamFormat(0x0700_0000_0000_0000)));
        // Milan's AAF and CRF, IEC 61883-6, and a vendor's format.
        assert!(!is_video_format(StreamFormat(0x0205_0220_0040_6000)));
        assert!(!is_video_format(StreamFormat(0x041a_6000_0000_bb80)));
        assert!(!is_video_format(StreamFormat(0x00a0_0208_4000_0800)));
        assert!(!is_video_format(StreamFormat(0x8300_0000_0000_0000)));
    }
}
