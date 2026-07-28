#!/bin/bash

docker container run --rm --name practice-tidb-container -p 4000:4000 -p 2379:2379 -p 3000:3000 practice-tidb-image