#!/bin/bash

set -e

targets=${@-"darwin/amd64 darwin/arm64 linux/amd64 linux/386 linux/arm linux/arm64 linux/riscv64 windows/amd64 windows/arm64"}

cd /src/trackshare
go generate ./...


VERSION_TRACKSHARE=$(grep -oP 'const versionTrackshare = "\K[^"]+' cmd/trackshare/Main.go)
VERSION_CLI=$(grep -oP 'const version = "v\K[^"]+' cmd/cli-uploader/cliflags/cliflags.go)
 
echo
echo "Trackshare version : ${VERSION_TRACKSHARE}"
echo "CLI version    : ${VERSION_CLI}"
echo


echo
echo "Building CLI Binary"
echo

for target in $targets; do
	os="$(echo $target | cut -d '/' -f1)"
	arch="$(echo $target | cut -d '/' -f2)"
	output="build/trackshare-cli"
	zipname="$output-${VERSION_CLI}_${os}-${arch}.zip"
	if [ $os = "windows" ]; then
		output+='.exe'
	fi

	echo "----> Building Trackshare CLI for $target"
	GOOS=$os GOARCH=$arch CGO_ENABLED=0 go build -ldflags="-s -w -X 'github.com/forceu/trackshare/internal/environment.Builder=Github Release Builder' -X 'github.com/forceu/trackshare/internal/environment.BuildTime=$(date)'" -o $output github.com/forceu/trackshare/cmd/cli-uploader
	zip -j $zipname $output >/dev/null
	rm $output
done

echo
echo "Building Main Binary"
echo

for target in $targets; do
	os="$(echo $target | cut -d '/' -f1)"
	arch="$(echo $target | cut -d '/' -f2)"
	output="build/trackshare"
	zipname="$output-${VERSION_TRACKSHARE}_${os}-${arch}.zip"
	if [ $os = "windows" ]; then
		output+='.exe'
	fi

	echo "----> Building Trackshare for $target"
	GOOS=$os GOARCH=$arch CGO_ENABLED=0 go build -ldflags="-s -w -X 'github.com/forceu/trackshare/internal/environment.Builder=Github Release Builder' -X 'github.com/forceu/trackshare/internal/environment.BuildTime=$(date)'" -o $output github.com/forceu/trackshare/cmd/trackshare
	zip -j $zipname $output >/dev/null
	rm $output
done


echo "----> Build is complete. List of files at build/:"
cd build/
ls -l trackshare-*
