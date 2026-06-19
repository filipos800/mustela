module core

pub type Handler = fn (data IEventData)
pub type WatchDescriptorType = map[int]string
