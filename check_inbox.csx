#!/usr/bin/env dotnet-script
// Check Scriptorfi inbox
using System;
using System.Net;
using System.Net.Security;
using System.Net.Sockets;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

var server = "premium339.web-hosting.com";
var port = 993;
var username = "hello@scriptorfi.com";
var password = "4QCXV-Qule8";

try {
    Console.Error.WriteLine("Connecting...");
    using var tcp = new TcpClient(server, port);
    using var ssl = new SslStream(tcp.GetStream(), false);
    ssl.AuthenticateAsClient(server);
    Console.Error.WriteLine("Connected and SSL'd.");

    using var writer = new StreamWriter(ssl) { AutoFlush = true, NewLine = "\r\n" };
    using var reader = new StreamReader(ssl);

    // Read greeting
    Thread.Sleep(500);
    string line;
    while ((line = reader.ReadLine()) != null) {
        Console.Error.WriteLine("G: " + line);
        if (line.StartsWith("* OK") || line.StartsWith("* PREAUTH")) break;
    }

    // Login
    writer.WriteLine("a001 LOGIN \"" + username + "\" \"" + password + "\"");
    Thread.Sleep(500);
    while ((line = reader.ReadLine()) != null) {
        Console.Error.WriteLine("L: " + line);
        if (line.StartsWith("a001")) break;
    }

    // Select INBOX
    writer.WriteLine("a002 SELECT INBOX");
    Thread.Sleep(1000);
    int totalMessages = 0;
    while ((line = reader.ReadLine()) != null) {
        Console.Error.WriteLine("S: " + line);
        var m = Regex.Match(line, @"^\* (\d+) EXISTS");
        if (m.Success) totalMessages = int.Parse(m.Groups[1].Value);
        if (line.StartsWith("a002")) break;
    }

    Console.Error.WriteLine($"Total messages: {totalMessages}");

    if (totalMessages > 0) {
        int start = Math.Max(1, totalMessages - 49);
        writer.WriteLine($"a003 FETCH {start}:{totalMessages} (FLAGS BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])");
        Thread.Sleep(3000);
        StringBuilder fetch = new StringBuilder();
        while ((line = reader.ReadLine()) != null) {
            fetch.AppendLine(line);
            if (line.StartsWith("a003")) break;
        }
        Console.WriteLine(fetch.ToString());
    }

    writer.WriteLine("a004 LOGOUT");
    Thread.Sleep(300);
} catch (Exception ex) {
    Console.Error.WriteLine("EXCEPTION: " + ex.ToString());
}
