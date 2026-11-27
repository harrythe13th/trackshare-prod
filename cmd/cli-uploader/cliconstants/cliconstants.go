package cliconstants

// MinTrackshareVersionInt is the minimum version of the trackshare server that is supported by the cli
const MinTrackshareVersionInt = 20205

// MinTrackshareVersionStr is the minimum version of the trackshare server that is supported by the cli
const MinTrackshareVersionStr = "2.2.5"

// DefaultConfigFileName is the default config file name
const DefaultConfigFileName = "trackshare-cli.json"

// DefaultUserConfigPathNoHome is the second config path, if ./DefaultConfigFileName does not exist
// Important: This path requires looking up with os.UserHomeDir() first
const DefaultUserConfigPathNoHome = ".config/trackshare-cli/" + DefaultConfigFileName

// DefaultUserConfigPathGlobal is the last config path, if no other path exists
const DefaultUserConfigPathGlobal = "/etc/trackshare-cli/" + DefaultConfigFileName

// DockerFolderConfig is the default config folder for an docker instance
const DockerFolderConfig = "/app/config/"

// DockerFolderConfigFile is the default config path for a docker instance
const DockerFolderConfigFile = DockerFolderConfig + "config.json"

// DockerFolderUpload is the default upload folder for a docker instance
const DockerFolderUpload = "/upload/"
