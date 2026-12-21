<?php
session_start();
session_destroy();
header('Location: login?deconnecte=1');
