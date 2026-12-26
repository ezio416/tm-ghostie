# Developing Ghostie

## Introduction

While Ghosts++ is a very useful and popular plugin, it does a lot of things that can (and have) break between game
updates, and its developer has not been very active or responsive. In 2026, the plugin was being automatically disabled
by its game version check, and while this *is* a good thing, it lasted from February until September. We had dozens, if
not hundreds, of players asking how to update the plugin because it wasn't working, so for each and every one of them,
we walked them through overriding that check in the settings. I think at one point there was even a pinned post on
Discord that we started linking to. It was ridiculous.

## Openplanet and Trackmania Updates
On 2026-10-03, Openplanet released an update (1.29.15) on the edge branch. This included an update to the Angelscript
language itself, which broke an exported function Ghosts++ was providing, and ultimately made it fail to compile. I made
a pull request fixing Ghosts++ (just in terms of compilation, there were other issues) on 2026-10-13. This sat dormant
for over 2 months. On 2026-12-15, Trackmania released their, "Update 2027" (even though they claimed the update in
January would be the last content update for the game). This broke Openplanet, which forced Miss to release a public
update right away, including the changes in the egde branch with it. This means that for everyone who played
Trackmania's new update and had Ghosts++ installed, it failed to compile. Questions started pouring in again, and Miss
decided to push a quick fix to the plugin just so it would compile for everyone again.

## Purpose

I started code-golfing Ghosts++ as a recent project of mine to do so for a lot of plugins (this was the 4th one thus
far). In case you're unaware, "code golf" is a fun game programmers play where they try to shrink a piece of source code
into as few characters as possible. This is usually done by removing abstractions, dead code paths, comments,
whitespace, and more. There will also be some optimizations done in order to reduce the amount of work the program is
doing, and therefore the number of legitimate code paths to take. Right away, this may sound like a great thing for
performance, considering the primary way to make computers faster is to make them literally do less, but it is actually
often the case that performance and source code length are inversely related. You *could* get a faster program, but you
*probably* won't. You can also get pretty extreme and make the code completely obfuscated, but I choose not to do so.

Why would someone want to do this then? It sounds like a lot of work for no benefit. I like code golf for the following
reasons:
  - it breaks a codebase down to its constituent parts, or "atoms" - the smallest blocks of code that accomplish definable, individual tasks
  - it forces one to look at every part of a codebase many times over, reinforcing understanding
  - it's fun!

In doing this for Ghosts++, I found myself at a point where I felt I could write something new to accomplish the same
goals, but in a way that keeps more of the future in mind. Plugin developers have lives and sometimes move on, even
though their works are still being used by thousands and still need love and care. I want Ghostie (and most of my
plugins, there are a lot) to be more maintainable for someone else looking at it later. I did technically work in
software, but I don't know (or really care to know) the "best" practices for software development, so don't expect that.
Expect an approach to maintainability that is explained through comments and this document.

## Real Stupidity

I see code as a form of art. When I write code, every single character is purposefully placed. This is not true when a
computer writes the code for you. I only use real stupidity in my projects.

## How Ghostie Works

lorem ipsum
