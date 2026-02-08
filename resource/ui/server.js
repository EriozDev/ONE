const fs = require('fs');

function SaveResourceFile(resourceName, fileName, data) {
    const filePath = GetResourcePath(resourceName) + "/" + fileName;
    try {
        fs.writeFileSync(filePath, data);
        return true;
    } catch (err) {
        return false;
    }
}

function LoadResourceFile(resourceName, fileName) {
    try {
        const filePath = GetResourcePath(resourceName) + "/" + fileName;
        const data = fs.readFileSync(filePath, "utf8");
        return data;
    } catch (err) {
        return null;
    }
}

function StopProcess() {
    process.exit(0);
}

exports("SaveResourceFile", SaveResourceFile);
exports("LoadResourceFile", LoadResourceFile);
exports("StopProcess", StopProcess);