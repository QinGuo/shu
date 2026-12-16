#!/usr/bin/env python3
"""Render original Q-style Song-ink character sprites for Shu Chapter 1 new cast.

Produces transparent 1000px-tall WebP sprites + SVG sources + source.json provenance
for uncle_guantao (余观涛), disciple_xiaotang (唐小棠), and disciple_yunzhou (顾云舟).
"""

import hashlib
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets" / "art" / "chapter1_cast"

UNCLE_GUANTAO_SVG = """<svg xmlns="http://www.w3.org/2000/svg" width="840" height="1000" viewBox="0 0 840 1000">
  <defs>
    <linearGradient id="skin" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#f4d6b5"/>
      <stop offset="100%" stop-color="#e5bc93"/>
    </linearGradient>
    <linearGradient id="hair" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#484b4d"/>
      <stop offset="60%" stop-color="#2f3235"/>
      <stop offset="100%" stop-color="#222528"/>
    </linearGradient>
    <linearGradient id="robeMain" x1="0" y1="0" x2="0.8" y2="1">
      <stop offset="0%" stop-color="#436562"/>
      <stop offset="55%" stop-color="#2e4a49"/>
      <stop offset="100%" stop-color="#203535"/>
    </linearGradient>
    <linearGradient id="robeInner" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#dce2d8"/>
      <stop offset="100%" stop-color="#b8c3b6"/>
    </linearGradient>
    <linearGradient id="goldTrim" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#d8be82"/>
      <stop offset="100%" stop-color="#9e824c"/>
    </linearGradient>
    <linearGradient id="jade" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#87b2a4"/>
      <stop offset="100%" stop-color="#4f7c71"/>
    </linearGradient>
    <linearGradient id="boot" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#4d3d33"/>
      <stop offset="100%" stop-color="#2d231d"/>
    </linearGradient>
  </defs>

  <!-- Diagonal sheathed sword across back -->
  <g stroke="#2a241f" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">
    <path d="M535 375 L640 245 L664 265 L560 398 Z" fill="#3a4c4b"/>
    <path d="M622 268 L646 288" stroke="url(#goldTrim)" stroke-width="10"/>
    <path d="M636 250 L692 182 L712 199 L656 266 Z" fill="#3b312a"/>
    <path d="M645 240 L664 256 M658 224 L677 240 M671 208 L690 224" stroke="#b99e67" stroke-width="4"/>
    <circle cx="705" cy="187" r="14" fill="url(#goldTrim)"/>
    <!-- Sword tassel -->
    <path d="M652 280 Q682 325 668 380" fill="none" stroke="#b59457" stroke-width="5"/>
    <path d="M668 380 L656 420 L680 422 Z" fill="#5e8c81"/>
    <!-- Lower scabbard peeking left -->
    <path d="M270 670 L180 785 L206 804 L298 688 Z" fill="#2d3c3b"/>
    <path d="M180 785 L206 804 L220 786 L194 767 Z" fill="url(#goldTrim)"/>
  </g>

  <!-- Back hair flow -->
  <path d="M275 310 Q235 420 265 545 Q315 515 350 475 L515 470 Q560 510 582 548 Q610 430 562 305 Z"
        fill="url(#hair)" stroke="#232527" stroke-width="6" stroke-linejoin="round"/>
  <path d="M286 380 Q276 445 294 505 M546 375 Q564 445 546 508"
        fill="none" stroke="#8c9296" stroke-width="4" opacity="0.55" stroke-linecap="round"/>

  <!-- Boots planted evenly on ground line y=948 -->
  <g stroke="#241e1a" stroke-width="6" stroke-linejoin="round">
    <path d="M332 825 L322 925 Q316 948 345 948 L398 948 Q410 946 406 926 L396 825 Z" fill="url(#boot)"/>
    <path d="M448 825 L440 926 Q436 946 450 948 L508 948 Q534 948 525 924 L512 825 Z" fill="url(#boot)"/>
    <path d="M325 896 Q364 904 402 896 M442 896 Q482 904 519 896" fill="none" stroke="#8c7453" stroke-width="5"/>
  </g>

  <!-- Lower layered Taoist robe -->
  <g stroke="#232928" stroke-width="6" stroke-linejoin="round">
    <path d="M312 560 L272 848 Q420 886 570 848 L528 560 Z" fill="#253839"/>
    <path d="M324 555 L292 830 Q356 854 415 846 L422 575 Z" fill="url(#robeMain)"/>
    <path d="M518 555 L548 830 Q484 854 422 846 L418 575 Z" fill="url(#robeMain)"/>
    <!-- Front apron tabard -->
    <path d="M380 612 L366 842 Q420 858 474 842 L460 612 Z" fill="#355654"/>
    <path d="M380 612 L366 842 Q420 858 474 842 L460 612 Z" fill="none" stroke="url(#goldTrim)" stroke-width="5"/>
    <!-- Cloud scroll embroidery at hem -->
    <path d="M384 812 Q402 798 420 812 Q438 824 456 810" fill="none" stroke="#c8ae74" stroke-width="4" opacity="0.8"/>
    <path d="M310 806 Q338 794 360 808 M480 808 Q504 794 532 806" fill="none" stroke="#c8ae74" stroke-width="4" opacity="0.75"/>
  </g>

  <!-- Torso & wide sleeves -->
  <g stroke="#232928" stroke-width="6" stroke-linejoin="round" stroke-linecap="round">
    <!-- Left sleeve hanging calmly -->
    <path d="M515 478 Q592 528 602 652 L538 684 Q514 622 496 575 Z" fill="url(#robeMain)"/>
    <path d="M538 684 Q572 670 602 652" fill="none" stroke="url(#goldTrim)" stroke-width="6"/>
    <!-- Left hand -->
    <path d="M542 674 Q548 708 564 705 Q578 702 574 672 Z" fill="url(#skin)" stroke="#5c4636" stroke-width="4"/>

    <!-- Core robe torso -->
    <path d="M322 478 Q420 448 522 478 L528 618 Q420 638 312 618 Z" fill="url(#robeMain)"/>
    <!-- Crossed Song collar -->
    <path d="M358 468 L422 556 L484 468 L508 478 L424 584 L336 478 Z" fill="url(#robeInner)"/>
    <path d="M358 468 L422 556 L484 468" fill="none" stroke="#537873" stroke-width="9"/>
    <path d="M342 478 L424 584 L504 478" fill="none" stroke="url(#goldTrim)" stroke-width="5"/>

    <!-- Waist sash & jade belt buckle -->
    <path d="M316 588 Q420 612 524 588 L528 622 Q420 644 312 622 Z" fill="#243334"/>
    <path d="M316 592 Q420 616 524 592 M314 618 Q420 640 526 618" fill="none" stroke="url(#goldTrim)" stroke-width="4"/>
    <rect x="400" y="592" width="42" height="34" rx="8" fill="url(#goldTrim)"/>
    <circle cx="421" cy="609" r="9" fill="url(#jade)" stroke="#334a46" stroke-width="3"/>

    <!-- Right arm raised toward chin/beard (watchful posture) -->
    <path d="M328 480 Q245 538 258 632 L334 624 Q346 572 382 522 Z" fill="url(#robeMain)"/>
    <path d="M258 632 Q296 632 334 624" fill="none" stroke="url(#goldTrim)" stroke-width="6"/>
    <!-- Sleeve cuff & fingers near chin -->
    <path d="M332 544 Q374 514 404 480 L422 496 Q388 538 348 566 Z" fill="#325250"/>
    <path d="M398 466 Q414 452 426 468 Q434 484 416 496 Q400 492 398 466 Z" fill="url(#skin)" stroke="#5c4636" stroke-width="4"/>
  </g>

  <!-- Neck & Head -->
  <path d="M392 438 L392 486 Q420 502 448 486 L448 438 Z" fill="#dfba94" stroke="#4a392d" stroke-width="4"/>

  <!-- Ears -->
  <ellipse cx="272" cy="316" rx="22" ry="30" fill="url(#skin)" stroke="#4a392d" stroke-width="5"/>
  <ellipse cx="566" cy="316" rx="22" ry="30" fill="url(#skin)" stroke="#4a392d" stroke-width="5"/>

  <!-- Face shape (chibi proportion, mature angular jaw hint) -->
  <path d="M276 268 Q272 150 418 148 Q564 150 562 268 Q564 398 490 444 Q420 476 348 444 Q274 398 276 268 Z"
        fill="url(#skin)" stroke="#45352a" stroke-width="6"/>

  <!-- Subtle cheekbone shading -->
  <ellipse cx="322" cy="356" rx="24" ry="11" fill="#c98d6e" opacity="0.24"/>
  <ellipse cx="514" cy="356" rx="24" ry="11" fill="#c98d6e" opacity="0.24"/>

  <!-- Eyes (sharp, watchful, angled slightly) -->
  <g>
    <!-- Left eye -->
    <path d="M316 306 Q346 286 384 304 Q376 340 346 342 Q320 340 316 306 Z" fill="#fbf8ef" stroke="#2c241e" stroke-width="4"/>
    <ellipse cx="352" cy="315" rx="16" ry="21" fill="#3a332b"/>
    <circle cx="351" cy="317" r="9" fill="#1d1814"/>
    <circle cx="345" cy="306" r="5" fill="#fffdf7"/>
    <path d="M308 302 Q346 282 390 304" fill="none" stroke="#241e1a" stroke-width="7" stroke-linecap="round"/>

    <!-- Right eye -->
    <path d="M448 304 Q486 286 518 306 Q514 340 486 342 Q456 340 448 304 Z" fill="#fbf8ef" stroke="#2c241e" stroke-width="4"/>
    <ellipse cx="480" cy="315" rx="16" ry="21" fill="#3a332b"/>
    <circle cx="479" cy="317" r="9" fill="#1d1814"/>
    <circle cx="473" cy="306" r="5" fill="#fffdf7"/>
    <path d="M442 304 Q486 282 526 302" fill="none" stroke="#241e1a" stroke-width="7" stroke-linecap="round"/>

    <!-- Sharp eyebrows -->
    <path d="M304 274 Q346 258 392 280" fill="none" stroke="#2c2c2e" stroke-width="11" stroke-linecap="round"/>
    <path d="M440 280 Q486 258 530 274" fill="none" stroke="#2c2c2e" stroke-width="11" stroke-linecap="round"/>
  </g>

  <!-- Nose, calm stern mouth, neat goatee/mustache -->
  <path d="M416 342 L410 358 L422 362" fill="none" stroke="#9e7458" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M390 388 Q418 380 448 388" fill="none" stroke="#5c3e2e" stroke-width="5" stroke-linecap="round"/>
  <!-- Mustache & short goatee -->
  <path d="M376 382 Q402 368 418 378 Q434 368 460 382 Q442 384 418 382 Q394 384 376 382 Z" fill="#37393b"/>
  <path d="M402 426 Q418 456 436 426 Q426 476 418 484 Q408 474 402 426 Z" fill="#37393b" stroke="#232527" stroke-width="3"/>

  <!-- Top hair, silver temples & Daoist crown -->
  <g stroke="#232527" stroke-width="6" stroke-linejoin="round">
    <!-- Topknot -->
    <path d="M366 132 Q378 72 418 68 Q460 72 472 132 Z" fill="url(#hair)"/>
    <!-- Bronze-jade hair crown & hairpin -->
    <path d="M358 138 Q418 110 478 138 L466 94 Q418 76 370 94 Z" fill="url(#goldTrim)"/>
    <path d="M388 122 Q418 102 448 122 L440 98 Q418 88 396 98 Z" fill="url(#jade)"/>
    <line x1="330" y1="108" x2="508" y2="108" stroke="url(#goldTrim)" stroke-width="8" stroke-linecap="round"/>
    <circle cx="328" cy="108" r="9" fill="url(#jade)"/>
    <circle cx="510" cy="108" r="9" fill="url(#jade)"/>

    <!-- Main hair volume & sweeping bangs -->
    <path d="M262 308 Q242 184 328 134 Q418 98 510 134 Q594 184 576 308
             Q554 270 538 226 Q506 258 476 218 Q444 268 408 214 Q366 266 322 216 Q292 264 262 308 Z"
          fill="url(#hair)"/>
    <!-- Grey/silver temple streaks -->
    <path d="M286 244 Q276 310 296 368 Q272 340 264 298 Z" fill="#9ea3a6" stroke="#36393c" stroke-width="3"/>
    <path d="M550 244 Q560 310 540 368 Q564 340 572 298 Z" fill="#9ea3a6" stroke="#36393c" stroke-width="3"/>
    <path d="M322 162 Q382 136 446 146 M464 152 Q514 166 544 206" fill="none" stroke="#8c9296" stroke-width="5" opacity="0.65" stroke-linecap="round"/>
  </g>
</svg>
"""

DISCIPLE_XIAOTANG_SVG = """<svg xmlns="http://www.w3.org/2000/svg" width="840" height="1000" viewBox="0 0 840 1000">
  <defs>
    <linearGradient id="skin" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#fbe0c4"/>
      <stop offset="100%" stop-color="#f0c8a4"/>
    </linearGradient>
    <linearGradient id="hair" x1="0" y1="0" x2="0.6" y2="1">
      <stop offset="0%" stop-color="#6b4b38"/>
      <stop offset="60%" stop-color="#4e3528"/>
      <stop offset="100%" stop-color="#3a261c"/>
    </linearGradient>
    <linearGradient id="tunic" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#f5efdf"/>
      <stop offset="100%" stop-color="#dfd5be"/>
    </linearGradient>
    <linearGradient id="sage" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#87ab7a"/>
      <stop offset="100%" stop-color="#5d8255"/>
    </linearGradient>
    <linearGradient id="redCord" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#c9604d"/>
      <stop offset="100%" stop-color="#963f32"/>
    </linearGradient>
    <linearGradient id="pouch" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#b98a5a"/>
      <stop offset="100%" stop-color="#875d39"/>
    </linearGradient>
    <linearGradient id="boot" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#6e4d39"/>
      <stop offset="100%" stop-color="#463022"/>
    </linearGradient>
  </defs>

  <!-- Back hair twin tails -->
  <g stroke="#342219" stroke-width="6" stroke-linejoin="round">
    <path d="M250 250 Q188 338 228 452 Q272 418 292 355 Z" fill="url(#hair)"/>
    <path d="M584 250 Q646 338 606 452 Q562 418 542 355 Z" fill="url(#hair)"/>
  </g>

  <!-- Boots planted neatly on ground line y=948 -->
  <g stroke="#332218" stroke-width="6" stroke-linejoin="round">
    <path d="M342 820 L336 922 Q332 948 362 948 L402 948 Q414 946 410 924 L402 820 Z" fill="url(#boot)"/>
    <path d="M446 820 L438 924 Q434 946 448 948 L492 948 Q518 948 510 922 L500 820 Z" fill="url(#boot)"/>
    <path d="M338 890 Q372 898 406 890 M440 890 Q474 898 506 890" fill="none" stroke="#c89e6b" stroke-width="5"/>
  </g>

  <!-- Layered sage-green & cream skirt -->
  <g stroke="#313d2e" stroke-width="6" stroke-linejoin="round">
    <path d="M312 630 L264 826 Q420 868 576 826 L528 630 Z" fill="url(#tunic)"/>
    <path d="M322 622 L288 804 Q420 842 552 804 L518 622 Z" fill="url(#sage)"/>
    <path d="M378 635 L364 818 Q420 834 476 818 L462 635 Z" fill="#efe7d3"/>
    <path d="M300 784 Q420 820 540 784" fill="none" stroke="#d9e4c5" stroke-width="4" opacity="0.8"/>
  </g>

  <!-- Upper tunic & lively arms -->
  <g stroke="#3b3328" stroke-width="6" stroke-linejoin="round" stroke-linecap="round">
    <!-- Left arm gesturing happily -->
    <path d="M510 510 Q592 528 618 594 L568 626 Q532 586 502 566 Z" fill="url(#tunic)"/>
    <path d="M568 626 Q596 610 618 594" fill="none" stroke="#6f9466" stroke-width="7"/>
    <ellipse cx="604" cy="614" rx="22" ry="19" fill="url(#skin)" stroke="#6c4d3b" stroke-width="4"/>

    <!-- Core off-white tunic -->
    <path d="M328 502 Q420 474 512 502 L526 648 Q420 668 314 648 Z" fill="url(#tunic)"/>
    <!-- Crossed green collar -->
    <path d="M358 492 L420 572 L482 492 L502 502 L420 598 L338 502 Z" fill="url(#sage)"/>

    <!-- Waist sash + red bow -->
    <path d="M320 612 Q420 634 520 612 L526 646 Q420 666 314 646 Z" fill="#63875a"/>
    <path d="M396 634 Q376 672 384 714 M444 634 Q464 672 456 714" fill="none" stroke="url(#redCord)" stroke-width="9"/>
    <circle cx="420" cy="634" r="14" fill="url(#redCord)"/>

    <!-- Woven herb satchel at hip -->
    <path d="M356 504 L496 668" fill="none" stroke="#7d5434" stroke-width="11"/>
    <rect x="462" y="652" width="96" height="84" rx="18" fill="url(#pouch)" stroke="#4d3320" stroke-width="5"/>
    <path d="M466 686 Q510 704 554 686" fill="none" stroke="#4d3320" stroke-width="5"/>
    <path d="M482 652 Q494 614 512 634 Q526 608 538 652" fill="#679658" stroke="#36542e" stroke-width="4"/>

    <!-- Right arm raised holding fresh mountain herb sprig -->
    <path d="M332 508 Q242 504 220 442 L268 416 Q296 456 346 480 Z" fill="url(#tunic)"/>
    <path d="M220 442 Q244 428 268 416" fill="none" stroke="#6f9466" stroke-width="7"/>
    <!-- Hand -->
    <ellipse cx="236" cy="422" rx="22" ry="20" fill="url(#skin)" stroke="#6c4d3b" stroke-width="4"/>
    <!-- Fresh mountain herb sprig -->
    <g stroke="#2f4f28" stroke-width="4">
      <path d="M236 420 Q208 365 190 310" fill="none" stroke="#4e7a3f" stroke-width="7"/>
      <ellipse cx="192" cy="342" rx="24" ry="12" transform="rotate(-32 192 342)" fill="#77ad5d"/>
      <ellipse cx="222" cy="364" rx="22" ry="11" transform="rotate(26 222 364)" fill="#89bd6e"/>
      <ellipse cx="176" cy="316" rx="20" ry="10" transform="rotate(-55 176 316)" fill="#6a9e52"/>
      <circle cx="190" cy="300" r="10" fill="#f2d26b"/>
      <circle cx="174" cy="314" r="7" fill="#f7e396"/>
      <circle cx="206" cy="312" r="7" fill="#f7e396"/>
    </g>
  </g>

  <!-- Neck & Head -->
  <path d="M396 462 L396 502 Q420 514 444 502 L444 462 Z" fill="#ecc49d" stroke="#593f2e" stroke-width="4"/>

  <!-- Ears -->
  <ellipse cx="282" cy="344" rx="21" ry="27" fill="url(#skin)" stroke="#593f2e" stroke-width="5"/>
  <ellipse cx="558" cy="344" rx="21" ry="27" fill="url(#skin)" stroke="#593f2e" stroke-width="5"/>

  <!-- Cheerful chibi face -->
  <path d="M284 300 Q282 178 420 176 Q558 178 556 300 Q558 430 486 468 Q420 492 354 468 Q282 430 284 300 Z"
        fill="url(#skin)" stroke="#4f3729" stroke-width="6"/>

  <!-- Rosy cheeks -->
  <ellipse cx="326" cy="382" rx="28" ry="14" fill="#e28b78" opacity="0.42"/>
  <ellipse cx="514" cy="382" rx="28" ry="14" fill="#e28b78" opacity="0.42"/>

  <!-- Happy curved smiling eyes -->
  <path d="M326 346 Q356 314 388 346" fill="none" stroke="#3a281e" stroke-width="9" stroke-linecap="round"/>
  <path d="M452 346 Q484 314 514 346" fill="none" stroke="#3a281e" stroke-width="9" stroke-linecap="round"/>
  <path d="M332 308 Q356 296 382 306 M458 306 Q484 296 508 308" fill="none" stroke="#4f3526" stroke-width="6" stroke-linecap="round"/>

  <!-- Bright open smile -->
  <path d="M392 396 Q420 426 448 396 Q420 404 392 396 Z" fill="#d47264" stroke="#5c3329" stroke-width="4" stroke-linejoin="round"/>

  <!-- Twin high buns with red cords & tiny golden flowers -->
  <g stroke="#342219" stroke-width="6" stroke-linejoin="round">
    <circle cx="282" cy="186" r="56" fill="url(#hair)"/>
    <circle cx="558" cy="186" r="56" fill="url(#hair)"/>
    <!-- Red hair ribbons -->
    <path d="M242 222 Q284 202 322 222" fill="none" stroke="url(#redCord)" stroke-width="14" stroke-linecap="round"/>
    <path d="M518 222 Q556 202 598 222" fill="none" stroke="url(#redCord)" stroke-width="14" stroke-linecap="round"/>
    <path d="M248 228 Q218 274 204 314 M592 228 Q622 274 636 314" fill="none" stroke="url(#redCord)" stroke-width="9" stroke-linecap="round"/>
    <!-- Floral hairpins -->
    <circle cx="312" cy="202" r="14" fill="#f3d478" stroke="#6b4e24" stroke-width="4"/>
    <circle cx="528" cy="202" r="14" fill="#f3d478" stroke="#6b4e24" stroke-width="4"/>

    <!-- Main hair & soft bangs -->
    <path d="M270 326 Q258 206 340 164 Q420 132 500 164 Q582 206 570 326
             Q548 286 526 248 Q492 296 462 248 Q428 302 394 248 Q358 296 318 248 Q294 288 270 326 Z"
          fill="url(#hair)"/>
    <path d="M332 190 Q416 158 504 190" fill="none" stroke="#966e54" stroke-width="5" opacity="0.55" stroke-linecap="round"/>
  </g>
</svg>
"""

DISCIPLE_YUNZHOU_SVG = """<svg xmlns="http://www.w3.org/2000/svg" width="840" height="1000" viewBox="0 0 840 1000">
  <defs>
    <linearGradient id="skin" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#f8dec2"/>
      <stop offset="100%" stop-color="#ebc49e"/>
    </linearGradient>
    <linearGradient id="hair" x1="0" y1="0" x2="0.8" y2="1">
      <stop offset="0%" stop-color="#3c424b"/>
      <stop offset="60%" stop-color="#262b33"/>
      <stop offset="100%" stop-color="#1b1f26"/>
    </linearGradient>
    <linearGradient id="scholarWhite" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#f7f4ea"/>
      <stop offset="100%" stop-color="#e2dccb"/>
    </linearGradient>
    <linearGradient id="indigo" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#537294"/>
      <stop offset="100%" stop-color="#354e6b"/>
    </linearGradient>
    <linearGradient id="fanPaper" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#f6eed8"/>
      <stop offset="100%" stop-color="#dfd0ae"/>
    </linearGradient>
    <linearGradient id="boot" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#414854"/>
      <stop offset="100%" stop-color="#272c35"/>
    </linearGradient>
  </defs>

  <!-- Flowing back hair -->
  <path d="M274 316 Q244 432 272 560 Q320 526 352 486 L496 486 Q532 528 574 560 Q598 432 566 316 Z"
        fill="url(#hair)" stroke="#1a1d22" stroke-width="6" stroke-linejoin="round"/>

  <!-- Cloth scholar boots planted evenly on y=948 -->
  <g stroke="#1e2229" stroke-width="6" stroke-linejoin="round">
    <path d="M342 824 L334 926 Q330 948 358 948 L402 948 Q414 946 410 926 L402 824 Z" fill="url(#boot)"/>
    <path d="M446 824 L438 926 Q434 946 448 948 L494 948 Q518 948 510 926 L500 824 Z" fill="url(#boot)"/>
    <path d="M336 930 L408 930 M440 930 L512 930" fill="none" stroke="#e4decb" stroke-width="6"/>
  </g>

  <!-- Long Song scholar robes -->
  <g stroke="#2a3545" stroke-width="6" stroke-linejoin="round">
    <path d="M312 566 L278 858 Q420 890 562 858 L528 566 Z" fill="url(#scholarWhite)"/>
    <path d="M286 838 Q420 870 554 838" fill="none" stroke="url(#indigo)" stroke-width="10"/>
    <!-- Vertical indigo sash & scholar tassel -->
    <path d="M388 616 L378 854 Q420 864 462 854 L452 616 Z" fill="#ebe6d8"/>
    <path d="M388 616 L378 854 M452 616 L462 854" fill="none" stroke="url(#indigo)" stroke-width="6"/>
  </g>

  <!-- Torso & wide scholarly sleeves -->
  <g stroke="#2a3545" stroke-width="6" stroke-linejoin="round" stroke-linecap="round">
    <!-- Left sleeve calmly folded at side -->
    <path d="M512 488 Q588 538 598 672 L530 698 Q508 634 494 574 Z" fill="url(#scholarWhite)"/>
    <path d="M530 698 Q566 686 598 672" fill="none" stroke="url(#indigo)" stroke-width="9"/>

    <!-- Core robe -->
    <path d="M326 488 Q420 458 514 488 L524 622 Q420 640 316 622 Z" fill="url(#scholarWhite)"/>
    <!-- Crossed indigo collar -->
    <path d="M358 478 L420 564 L482 478 L504 488 L420 594 L336 488 Z" fill="url(#indigo)"/>
    <path d="M366 476 L420 548 L474 476" fill="none" stroke="#f7f4ea" stroke-width="8"/>

    <!-- Waist cord & jade pendant -->
    <path d="M320 596 Q420 618 520 596 L524 624 Q420 644 316 624 Z" fill="url(#indigo)"/>
    <path d="M406 622 Q398 686 404 748 M434 622 Q442 686 436 748" fill="none" stroke="#47668a" stroke-width="7"/>
    <circle cx="420" cy="616" r="12" fill="#89b0a8" stroke="#2c4445" stroke-width="4"/>

    <!-- Right sleeve raised holding half-open paper fan -->
    <path d="M332 492 Q256 544 268 656 L342 644 Q352 590 384 552 Z" fill="url(#scholarWhite)"/>
    <path d="M268 656 Q304 652 342 644" fill="none" stroke="url(#indigo)" stroke-width="9"/>
    <!-- Painted folding fan -->
    <g>
      <path d="M342 598 L214 522 Q262 440 356 468 Z" fill="url(#fanPaper)" stroke="#4c3e2e" stroke-width="5"/>
      <!-- Subtle ink mountain stroke on fan -->
      <path d="M250 518 Q282 486 306 508 Q322 494 340 514" fill="none" stroke="#5b6f7a" stroke-width="5" opacity="0.65"/>
      <path d="M342 598 L244 494 M342 598 L280 474 M342 598 L318 468" fill="none" stroke="#7c6347" stroke-width="3" opacity="0.7"/>
      <ellipse cx="348" cy="596" rx="22" ry="18" fill="url(#skin)" stroke="#5c4636" stroke-width="4"/>
    </g>
  </g>

  <!-- Neck & Head -->
  <path d="M396 446 L396 488 Q420 502 444 488 L444 446 Z" fill="#e4be9a" stroke="#4a392d" stroke-width="4"/>

  <!-- Ears -->
  <ellipse cx="280" cy="326" rx="21" ry="28" fill="url(#skin)" stroke="#4a392d" stroke-width="5"/>
  <ellipse cx="560" cy="326" rx="21" ry="28" fill="url(#skin)" stroke="#4a392d" stroke-width="5"/>

  <!-- Face -->
  <path d="M282 282 Q280 162 420 160 Q560 162 558 282 Q560 412 488 452 Q420 478 352 452 Q280 412 282 282 Z"
        fill="url(#skin)" stroke="#433429" stroke-width="6"/>

  <!-- Soft cheeks -->
  <ellipse cx="326" cy="366" rx="24" ry="11" fill="#d99684" opacity="0.32"/>
  <ellipse cx="514" cy="366" rx="24" ry="11" fill="#d99684" opacity="0.32"/>

  <!-- Calm gentle eyes -->
  <g>
    <ellipse cx="354" cy="326" rx="26" ry="28" fill="#fbf9f2" stroke="#2c2824" stroke-width="4"/>
    <ellipse cx="355" cy="328" rx="16" ry="20" fill="#3a4557"/>
    <circle cx="354" cy="330" r="8" fill="#1b2029"/>
    <circle cx="348" cy="320" r="5" fill="#ffffff"/>

    <ellipse cx="486" cy="326" rx="26" ry="28" fill="#fbf9f2" stroke="#2c2824" stroke-width="4"/>
    <ellipse cx="485" cy="328" rx="16" ry="20" fill="#3a4557"/>
    <circle cx="486" cy="330" r="8" fill="#1b2029"/>
    <circle cx="480" cy="320" r="5" fill="#ffffff"/>

    <path d="M324 282 Q354 274 384 284 M456 284 Q486 274 516 282" fill="none" stroke="#2f333b" stroke-width="7" stroke-linecap="round"/>
  </g>

  <!-- Round dark-rimmed scholar spectacles -->
  <g fill="#ffffff" fill-opacity="0.16" stroke="#2c2a29" stroke-width="7">
    <circle cx="354" cy="328" r="44"/>
    <circle cx="486" cy="328" r="44"/>
    <path d="M398 326 Q420 318 442 326" fill="none" stroke="#2c2a29" stroke-width="6"/>
    <line x1="286" y1="322" x2="310" y2="326" stroke="#2c2a29" stroke-width="5"/>
    <line x1="530" y1="326" x2="554" y2="322" stroke="#2c2a29" stroke-width="5"/>
  </g>

  <!-- Gentle observant smile -->
  <path d="M400 398 Q420 412 440 398" fill="none" stroke="#6b4b3c" stroke-width="5" stroke-linecap="round"/>

  <!-- Neat topknot & blue-white ribbon + dark hair bangs -->
  <g stroke="#1b1f26" stroke-width="6" stroke-linejoin="round">
    <path d="M376 140 Q388 86 420 82 Q452 86 464 140 Z" fill="url(#hair)"/>
    <path d="M372 136 Q420 118 468 136" fill="none" stroke="#6c8fb5" stroke-width="14" stroke-linecap="round"/>
    <path d="M454 134 Q492 162 508 206" fill="none" stroke="#e8eff5" stroke-width="8" stroke-linecap="round"/>
    <path d="M266 318 Q254 192 336 144 Q420 110 504 144 Q586 192 574 318
             Q552 276 528 232 Q498 282 464 234 Q424 288 386 234 Q352 280 316 232 Q292 276 266 318 Z"
          fill="url(#hair)"/>
    <path d="M332 174 Q420 144 506 174" fill="none" stroke="#667080" stroke-width="5" opacity="0.55" stroke-linecap="round"/>
  </g>
</svg>
"""

SPRITES = {
    "uncle_guantao": {
        "svg": UNCLE_GUANTAO_SVG,
        "name": "余观涛",
        "pose": "calm watchful standing with sheathed back sword",
    },
    "disciple_xiaotang": {
        "svg": DISCIPLE_XIAOTANG_SVG,
        "name": "唐小棠",
        "pose": "cheerful grounded standing holding fresh mountain herbs",
    },
    "disciple_yunzhou": {
        "svg": DISCIPLE_YUNZHOU_SVG,
        "name": "顾云舟",
        "pose": "composed scholar standing with half-open folding fan",
    },
}


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    records = []
    with tempfile.TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)
        for char_id, meta in SPRITES.items():
            svg_path = OUT_DIR / f"{char_id}.svg"
            svg_path.write_text(meta["svg"], encoding="utf-8")
            raw_png = tmp_dir / f"{char_id}.png"
            webp_path = OUT_DIR / f"{char_id}.webp"
            subprocess.run(
                ["inkscape", str(svg_path), "--export-type=png", f"--export-filename={raw_png}", "--export-height=1040"],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            subprocess.run(
                [
                    "magick",
                    str(raw_png),
                    "-trim",
                    "+repage",
                    "-resize",
                    "x1000",
                    "-define",
                    "webp:lossless=false",
                    "-quality",
                    "91",
                    str(webp_path),
                ],
                check=True,
            )
            ident = subprocess.check_output(["magick", "identify", "-format", "%w %h", str(webp_path)], text=True).strip()
            w, h = [int(v) for v in ident.split()]
            records.append(
                {
                    "character_id": char_id,
                    "name": meta["name"],
                    "svg": f"res://assets/art/chapter1_cast/{char_id}.svg",
                    "svg_sha256": sha256_file(svg_path),
                    "asset": f"res://assets/art/chapter1_cast/{char_id}.webp",
                    "sha256": sha256_file(webp_path),
                    "size": [w, h],
                    "pose": meta["pose"],
                }
            )
            print(f"Rendered {char_id}.webp ({w}x{h})")
    provenance = {
        "author": "Original Shu vector artwork authored locally for Chapter 1 cast",
        "license": "Original Shu project asset derived from user-supplied docs/concepts/03-character-roster.png",
        "reference": "docs/concepts/03-character-roster.png",
        "reference_sha256": sha256_file(ROOT / "docs" / "concepts" / "03-character-roster.png"),
        "tool": "tools/render_chapter1_cast.py (Inkscape + ImageMagick WebP q=91)",
        "sprites": records,
    }
    (OUT_DIR / "source.json").write_text(json.dumps(provenance, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
