package environment

import (
	"github.com/forceu/trackshare/internal/test"
	"os"
	"testing"
)

var returnCode = 0

func TestMain(m *testing.M) {

	osExit = func(code int) {
		returnCode = code
	}
	exitVal := m.Run()
	os.Exit(exitVal)
}

func TestTempDir(t *testing.T) {
	test.IsEqualString(t, os.Getenv("TMPDIR"), "")
	New()
	test.IsEqualString(t, os.Getenv("TMPDIR"), "")
	IsDocker = "true"
	New()
	test.IsEqualString(t, os.Getenv("TMPDIR"), "data")
	os.Setenv("TMPDIR", "test")
	New()
	test.IsEqualString(t, os.Getenv("TMPDIR"), "test")
	os.Unsetenv("TMPDIR")
	IsDocker = "false"
}

func TestEnvLoad(t *testing.T) {
	os.Setenv("TRACKSHARE_CONFIG_DIR", "test")
	os.Setenv("TRACKSHARE_CONFIG_FILE", "test2")
	os.Setenv("TRACKSHARE_LENGTH_ID", "7")
	env := New()
	test.IsEqualString(t, env.ConfigPath, "test/test2")
	test.IsEqualInt(t, env.LengthId, 7)
	os.Setenv("TRACKSHARE_LENGTH_ID", "3")
	env = New()
	test.IsEqualInt(t, env.LengthId, 5)
	os.Setenv("TRACKSHARE_LENGTH_ID", "86")
	env = New()
	test.IsEqualInt(t, env.LengthId, 86)
	os.Unsetenv("TRACKSHARE_LENGTH_ID")
	os.Setenv("TRACKSHARE_MIN_LENGTH_PASSWORD", "12")
	env = New()
	test.IsEqualInt(t, env.MinLengthPassword, 12)
	os.Unsetenv("TRACKSHARE_MIN_LENGTH_PASSWORD")
	env = New()
	os.Setenv("TRACKSHARE_LENGTH_ID", "15")
	os.Setenv("TRACKSHARE_MAX_MEMORY_UPLOAD", "0")
	os.Setenv("TRACKSHARE_MAX_FILESIZE", "0")
	env = New()
	test.IsEqualInt(t, env.LengthId, 15)
	test.IsEqualInt(t, env.MaxFileSize, 5)
	test.IsEqualInt(t, env.MaxMemory, 5)
	os.Setenv("TRACKSHARE_MAX_FILESIZE", "invalid")
	returnCode = 0
	New()
	test.IsEqualInt(t, returnCode, 1)
	os.Unsetenv("TRACKSHARE_MAX_FILESIZE")
}

func TestIsAwsProvided(t *testing.T) {
	os.Unsetenv("TRACKSHARE_AWS_BUCKET")
	os.Unsetenv("TRACKSHARE_AWS_REGION")
	os.Unsetenv("TRACKSHARE_AWS_KEY")
	os.Unsetenv("TRACKSHARE_AWS_KEY_SECRET")
	env := New()
	test.IsEqualBool(t, env.IsAwsProvided(), false)
	os.Setenv("TRACKSHARE_AWS_BUCKET", "test")
	os.Setenv("TRACKSHARE_AWS_REGION", "test")
	os.Setenv("TRACKSHARE_AWS_KEY", "test")
	os.Setenv("TRACKSHARE_AWS_KEY_SECRET", "test")
	env = New()
	test.IsEqualBool(t, env.IsAwsProvided(), true)
}

func TestGetConfigPaths(t *testing.T) {
	configPath, configDir, configFile, awsConfig := GetConfigPaths()
	test.IsEqualString(t, configPath, "test/test2")
	test.IsEqualString(t, configDir, "test")
	test.IsEqualString(t, configFile, "test2")
	test.IsEqualString(t, awsConfig, "test/cloudconfig.yml")
}
