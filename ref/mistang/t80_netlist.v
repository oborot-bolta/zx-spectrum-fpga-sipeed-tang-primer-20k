module t80_reg_Brtl
  (input  clk,
   input  cen,
   input  weh,
   input  wel,
   input  [2:0] addra,
   input  [2:0] addrb,
   input  [2:0] addrc,
   input  [7:0] dih,
   input  [7:0] dil,
   output [7:0] doah,
   output [7:0] doal,
   output [7:0] dobh,
   output [7:0] dobl,
   output [7:0] doch,
   output [7:0] docl,
   output [127:0] dor,
   input  dirset,
   input  [127:0] dir);
  wire [63:0] regsh;
  wire [63:0] regsl;
  wire [7:0] n8263;
  wire [7:0] n8264;
  wire [7:0] n8265;
  wire [7:0] n8266;
  wire [7:0] n8267;
  wire [7:0] n8268;
  wire [7:0] n8269;
  wire [7:0] n8270;
  wire [7:0] n8271;
  wire [7:0] n8272;
  wire [7:0] n8273;
  wire [7:0] n8274;
  wire [7:0] n8275;
  wire [7:0] n8276;
  wire [7:0] n8277;
  wire [7:0] n8278;
  wire [2:0] n8281;
  wire [63:0] n8284;
  wire [2:0] n8287;
  wire [63:0] n8290;
  wire n8291;
  wire n8292;
  wire [63:0] n8293;
  wire [63:0] n8294;
  wire [63:0] n8295;
  wire [63:0] n8296;
  wire [2:0] n8302;
  wire [2:0] n8307;
  wire [2:0] n8312;
  wire [2:0] n8317;
  wire [2:0] n8322;
  wire [2:0] n8327;
  wire [7:0] n8330;
  wire [7:0] n8331;
  wire [15:0] n8332;
  wire [7:0] n8333;
  wire [23:0] n8334;
  wire [7:0] n8335;
  wire [31:0] n8336;
  wire [7:0] n8337;
  wire [39:0] n8338;
  wire [7:0] n8339;
  wire [47:0] n8340;
  wire [7:0] n8341;
  wire [55:0] n8342;
  wire [7:0] n8343;
  wire [63:0] n8344;
  wire [7:0] n8345;
  wire [71:0] n8346;
  wire [7:0] n8347;
  wire [79:0] n8348;
  wire [7:0] n8349;
  wire [87:0] n8350;
  wire [7:0] n8351;
  wire [95:0] n8352;
  wire [7:0] n8353;
  wire [103:0] n8354;
  wire [7:0] n8355;
  wire [111:0] n8356;
  wire [7:0] n8357;
  wire [119:0] n8358;
  wire [7:0] n8359;
  wire [127:0] n8360;
  reg [63:0] n8361;
  reg [63:0] n8362;
  wire n8363;
  wire n8364;
  wire n8365;
  wire n8366;
  wire n8367;
  wire n8368;
  wire n8369;
  wire n8370;
  wire n8371;
  wire n8372;
  wire n8373;
  wire n8374;
  wire n8375;
  wire n8376;
  wire n8377;
  wire n8378;
  wire n8379;
  wire n8380;
  wire [7:0] n8381;
  wire [7:0] n8382;
  wire [7:0] n8383;
  wire [7:0] n8384;
  wire [7:0] n8385;
  wire [7:0] n8386;
  wire [7:0] n8387;
  wire [7:0] n8388;
  wire [7:0] n8389;
  wire [7:0] n8390;
  wire [7:0] n8391;
  wire [7:0] n8392;
  wire [7:0] n8393;
  wire [7:0] n8394;
  wire [7:0] n8395;
  wire [7:0] n8396;
  wire [63:0] n8397;
  wire n8398;
  wire n8399;
  wire n8400;
  wire n8401;
  wire n8402;
  wire n8403;
  wire n8404;
  wire n8405;
  wire n8406;
  wire n8407;
  wire n8408;
  wire n8409;
  wire n8410;
  wire n8411;
  wire n8412;
  wire n8413;
  wire n8414;
  wire n8415;
  wire [7:0] n8416;
  wire [7:0] n8417;
  wire [7:0] n8418;
  wire [7:0] n8419;
  wire [7:0] n8420;
  wire [7:0] n8421;
  wire [7:0] n8422;
  wire [7:0] n8423;
  wire [7:0] n8424;
  wire [7:0] n8425;
  wire [7:0] n8426;
  wire [7:0] n8427;
  wire [7:0] n8428;
  wire [7:0] n8429;
  wire [7:0] n8430;
  wire [7:0] n8431;
  wire [63:0] n8432;
  wire [7:0] n8433;
  wire [7:0] n8434;
  wire [7:0] n8435;
  wire [7:0] n8436;
  wire [7:0] n8437;
  wire [7:0] n8438;
  assign doah = n8433; //(module output)
  assign doal = n8434; //(module output)
  assign dobh = n8435; //(module output)
  assign dobl = n8436; //(module output)
  assign doch = n8437; //(module output)
  assign docl = n8438; //(module output)
  assign dor = n8360; //(module output)
  /*# upstream/rtl/T80/T80_Reg.vhd:101:16 */
  assign regsh = n8361; // (signal)
  /*# upstream/rtl/T80/T80_Reg.vhd:102:16 */
  assign regsl = n8362; // (signal)
  /*# upstream/rtl/T80/T80_Reg.vhd:110:48 */
  assign n8263 = dir[7:0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:111:48 */
  assign n8264 = dir[15:8]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:113:48 */
  assign n8265 = dir[23:16]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:114:48 */
  assign n8266 = dir[31:24]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:116:48 */
  assign n8267 = dir[39:32]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:117:48 */
  assign n8268 = dir[47:40]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:119:48 */
  assign n8269 = dir[55:48]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:120:48 */
  assign n8270 = dir[63:56]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:122:48 */
  assign n8271 = dir[71:64]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:123:48 */
  assign n8272 = dir[79:72]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:125:48 */
  assign n8273 = dir[87:80]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:126:48 */
  assign n8274 = dir[95:88]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:128:48 */
  assign n8275 = dir[103:96]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:129:48 */
  assign n8276 = dir[111:104]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:131:48 */
  assign n8277 = dir[119:112]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:132:48 */
  assign n8278 = dir[127:120]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:47 */
  assign n8281 = 3'b111 - addra;
  /*# upstream/rtl/T80/T80_Reg.vhd:133:25 */
  assign n8284 = n8291 ? n8397 : regsh;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:47 */
  assign n8287 = 3'b111 - addra;
  /*# upstream/rtl/T80/T80_Reg.vhd:133:25 */
  assign n8290 = n8292 ? n8432 : regsl;
  /*# upstream/rtl/T80/T80_Reg.vhd:133:25 */
  assign n8291 = weh & cen;
  /*# upstream/rtl/T80/T80_Reg.vhd:133:25 */
  assign n8292 = wel & cen;
  /*# upstream/rtl/T80/T80_Reg.vhd:109:25 */
  assign n8293 = {n8264, n8266, n8268, n8270, n8272, n8274, n8276, n8278};
  /*# upstream/rtl/T80/T80_Reg.vhd:109:25 */
  assign n8294 = dirset ? n8293 : n8284;
  /*# upstream/rtl/T80/T80_Reg.vhd:109:25 */
  assign n8295 = {n8263, n8265, n8267, n8269, n8271, n8273, n8275, n8277};
  /*# upstream/rtl/T80/T80_Reg.vhd:109:25 */
  assign n8296 = dirset ? n8295 : n8290;
  /*# upstream/rtl/T80/T80_Reg.vhd:144:23 */
  assign n8302 = 3'b111 - addra;
  /*# upstream/rtl/T80/T80_Reg.vhd:145:23 */
  assign n8307 = 3'b111 - addra;
  /*# upstream/rtl/T80/T80_Reg.vhd:146:23 */
  assign n8312 = 3'b111 - addrb;
  /*# upstream/rtl/T80/T80_Reg.vhd:147:23 */
  assign n8317 = 3'b111 - addrb;
  /*# upstream/rtl/T80/T80_Reg.vhd:148:23 */
  assign n8322 = 3'b111 - addrc;
  /*# upstream/rtl/T80/T80_Reg.vhd:149:23 */
  assign n8327 = 3'b111 - addrc;
  /*# upstream/rtl/T80/T80_Reg.vhd:150:22 */
  assign n8330 = regsh[7:0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:33 */
  assign n8331 = regsl[7:0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:26 */
  assign n8332 = {n8330, n8331};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:44 */
  assign n8333 = regsh[15:8]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:37 */
  assign n8334 = {n8332, n8333};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:55 */
  assign n8335 = regsl[15:8]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:48 */
  assign n8336 = {n8334, n8335};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:66 */
  assign n8337 = regsh[23:16]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:59 */
  assign n8338 = {n8336, n8337};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:77 */
  assign n8339 = regsl[23:16]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:70 */
  assign n8340 = {n8338, n8339};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:88 */
  assign n8341 = regsh[31:24]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:81 */
  assign n8342 = {n8340, n8341};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:99 */
  assign n8343 = regsl[31:24]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:92 */
  assign n8344 = {n8342, n8343};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:110 */
  assign n8345 = regsh[39:32]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:103 */
  assign n8346 = {n8344, n8345};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:121 */
  assign n8347 = regsl[39:32]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:114 */
  assign n8348 = {n8346, n8347};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:132 */
  assign n8349 = regsh[47:40]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:125 */
  assign n8350 = {n8348, n8349};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:143 */
  assign n8351 = regsl[47:40]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:136 */
  assign n8352 = {n8350, n8351};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:154 */
  assign n8353 = regsh[55:48]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:147 */
  assign n8354 = {n8352, n8353};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:165 */
  assign n8355 = regsl[55:48]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:158 */
  assign n8356 = {n8354, n8355};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:176 */
  assign n8357 = regsh[63:56]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:169 */
  assign n8358 = {n8356, n8357};
  /*# upstream/rtl/T80/T80_Reg.vhd:150:187 */
  assign n8359 = regsl[63:56]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:150:180 */
  assign n8360 = {n8358, n8359};
  /*# upstream/rtl/T80/T80_Reg.vhd:108:17 */
  always @(posedge clk)
    n8361 <= n8294;
  /*# upstream/rtl/T80/T80_Reg.vhd:108:17 */
  always @(posedge clk)
    n8362 <= n8296;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8363 = n8281[2]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8364 = ~n8363;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8365 = n8281[1]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8366 = ~n8365;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8367 = n8364 & n8366;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8368 = n8364 & n8365;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8369 = n8363 & n8366;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8370 = n8363 & n8365;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8371 = n8281[0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8372 = ~n8371;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8373 = n8367 & n8372;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8374 = n8367 & n8371;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8375 = n8368 & n8372;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8376 = n8368 & n8371;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8377 = n8369 & n8372;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8378 = n8369 & n8371;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8379 = n8370 & n8372;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8380 = n8370 & n8371;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8381 = regsh[7:0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8382 = n8373 ? dih : n8381;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8383 = regsh[15:8]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8384 = n8374 ? dih : n8383;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8385 = regsh[23:16]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8386 = n8375 ? dih : n8385;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8387 = regsh[31:24]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8388 = n8376 ? dih : n8387;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8389 = regsh[39:32]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8390 = n8377 ? dih : n8389;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8391 = regsh[47:40]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8392 = n8378 ? dih : n8391;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8393 = regsh[55:48]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8394 = n8379 ? dih : n8393;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8395 = regsh[63:56]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8396 = n8380 ? dih : n8395;
  /*# upstream/rtl/T80/T80_Reg.vhd:135:41 */
  assign n8397 = {n8396, n8394, n8392, n8390, n8388, n8386, n8384, n8382};
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8398 = n8287[2]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8399 = ~n8398;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8400 = n8287[1]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8401 = ~n8400;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8402 = n8399 & n8401;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8403 = n8399 & n8400;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8404 = n8398 & n8401;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8405 = n8398 & n8400;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8406 = n8287[0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8407 = ~n8406;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8408 = n8402 & n8407;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8409 = n8402 & n8406;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8410 = n8403 & n8407;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8411 = n8403 & n8406;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8412 = n8404 & n8407;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8413 = n8404 & n8406;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8414 = n8405 & n8407;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8415 = n8405 & n8406;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8416 = regsl[7:0]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8417 = n8408 ? dil : n8416;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8418 = regsl[15:8]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8419 = n8409 ? dil : n8418;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8420 = regsl[23:16]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8421 = n8410 ? dil : n8420;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8422 = regsl[31:24]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8423 = n8411 ? dil : n8422;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8424 = regsl[39:32]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8425 = n8412 ? dil : n8424;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8426 = regsl[47:40]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8427 = n8413 ? dil : n8426;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8428 = regsl[55:48]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8429 = n8414 ? dil : n8428;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8430 = regsl[63:56]; // extract
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8431 = n8415 ? dil : n8430;
  /*# upstream/rtl/T80/T80_Reg.vhd:138:41 */
  assign n8432 = {n8431, n8429, n8427, n8425, n8423, n8421, n8419, n8417};
  /*# upstream/rtl/T80/T80_Reg.vhd:144:23 */
  assign n8433 = regsh[n8302 * 8 +: 8]; //(Bmux)
  /*# upstream/rtl/T80/T80_Reg.vhd:145:23 */
  assign n8434 = regsl[n8307 * 8 +: 8]; //(Bmux)
  /*# upstream/rtl/T80/T80_Reg.vhd:146:23 */
  assign n8435 = regsh[n8312 * 8 +: 8]; //(Bmux)
  /*# upstream/rtl/T80/T80_Reg.vhd:147:23 */
  assign n8436 = regsl[n8317 * 8 +: 8]; //(Bmux)
  /*# upstream/rtl/T80/T80_Reg.vhd:148:23 */
  assign n8437 = regsh[n8322 * 8 +: 8]; //(Bmux)
  /*# upstream/rtl/T80/T80_Reg.vhd:149:23 */
  assign n8438 = regsl[n8327 * 8 +: 8]; //(Bmux)
endmodule

module t80_alu_Brtl_0_0_1_2_3_4_5_6_7
  (input  arith16,
   input  z16,
   input  [15:0] wz,
   input  [1:0] xy_state,
   input  [3:0] alu_op,
   input  rot_akku,
   input  [5:0] ir,
   input  [1:0] iset,
   input  [7:0] busa,
   input  [7:0] busb,
   input  [7:0] f_in,
   output [7:0] q,
   output [7:0] f_out);
  wire usecarry;
  wire carry7_v;
  wire overflow_v;
  wire halfcarry_v;
  wire carry_v;
  wire [7:0] q_v;
  wire [7:0] bitmask;
  wire [2:0] n7675;
  wire n7678;
  wire n7681;
  wire n7684;
  wire n7687;
  wire n7690;
  wire n7693;
  wire n7696;
  wire [6:0] n7698;
  reg [7:0] n7699;
  wire n7700;
  wire n7701;
  wire n7702;
  wire n7703;
  wire [3:0] n7705;
  wire [3:0] n7706;
  wire n7707;
  wire n7708;
  wire n7709;
  wire n7710;
  wire n7711;
  wire [3:0] n7716;
  wire [3:0] n7717;
  wire [4:0] n7720;
  wire [5:0] n7721;
  wire [4:0] n7723;
  wire [5:0] n7725;
  wire [5:0] n7726;
  wire n7728;
  wire [3:0] n7729;
  wire [2:0] n7731;
  wire [2:0] n7732;
  wire n7733;
  wire [2:0] n7738;
  wire [2:0] n7739;
  wire [3:0] n7742;
  wire [4:0] n7743;
  wire [3:0] n7745;
  wire [4:0] n7747;
  wire [4:0] n7748;
  wire n7750;
  wire [2:0] n7751;
  wire n7753;
  wire n7754;
  wire n7755;
  wire n7760;
  wire n7761;
  wire [1:0] n7764;
  wire [2:0] n7765;
  wire [1:0] n7767;
  wire [2:0] n7769;
  wire [2:0] n7770;
  wire n7772;
  wire n7773;
  wire n7776;
  wire [2:0] n7784;
  wire n7786;
  wire n7788;
  wire n7789;
  wire n7791;
  wire n7792;
  wire n7794;
  wire n7796;
  wire n7797;
  wire n7799;
  wire n7800;
  wire [7:0] n7801;
  wire n7804;
  wire [7:0] n7805;
  wire n7808;
  wire [7:0] n7809;
  wire [3:0] n7811;
  reg n7812;
  reg n7813;
  wire n7814;
  reg n7815;
  reg n7816;
  reg [7:0] n7817;
  wire [2:0] n7818;
  wire n7820;
  wire n7821;
  wire n7822;
  wire n7823;
  wire n7824;
  wire n7825;
  wire n7826;
  wire n7828;
  wire n7830;
  wire n7831;
  wire n7833;
  wire n7834;
  wire [2:0] n7835;
  wire n7837;
  wire n7839;
  wire n7840;
  wire n7842;
  wire n7843;
  wire n7845;
  wire n7846;
  wire n7848;
  wire n7849;
  wire n7850;
  wire n7851;
  wire n7852;
  wire n7853;
  wire n7854;
  wire n7855;
  wire n7856;
  wire n7857;
  wire n7858;
  wire n7859;
  wire n7860;
  wire n7861;
  wire n7862;
  wire n7863;
  wire n7864;
  wire n7865;
  reg n7866;
  wire n7867;
  wire n7868;
  wire n7869;
  wire [1:0] n7870;
  wire n7871;
  wire [1:0] n7872;
  wire [1:0] n7873;
  wire n7875;
  wire n7877;
  wire n7878;
  wire n7880;
  wire n7881;
  wire n7883;
  wire n7884;
  wire n7886;
  wire n7887;
  wire n7889;
  wire n7890;
  wire n7892;
  wire n7893;
  wire n7895;
  wire n7896;
  wire n7897;
  wire n7900;
  wire n7901;
  wire [8:0] n7902;
  wire [3:0] n7903;
  wire n7905;
  wire n7906;
  wire n7907;
  wire [8:0] n7908;
  wire [3:0] n7909;
  wire n7911;
  wire n7914;
  wire [8:0] n7915;
  wire [8:0] n7917;
  wire n7918;
  wire [8:0] n7919;
  wire [8:0] n7920;
  wire [4:0] n7921;
  wire n7923;
  wire n7924;
  wire n7925;
  wire [8:0] n7927;
  wire [8:0] n7928;
  wire [8:0] n7929;
  wire [3:0] n7930;
  wire n7932;
  wire n7933;
  wire n7934;
  wire [8:0] n7935;
  wire [3:0] n7936;
  wire n7938;
  wire n7940;
  wire [8:0] n7941;
  wire [7:0] n7942;
  wire [7:0] n7944;
  wire n7945;
  wire [7:0] n7946;
  wire n7948;
  wire n7949;
  wire n7950;
  wire [8:0] n7951;
  wire [8:0] n7953;
  wire [8:0] n7954;
  wire [8:0] n7955;
  wire n7956;
  wire [8:0] n7957;
  wire n7958;
  wire n7959;
  wire n7960;
  wire n7961;
  wire n7962;
  wire [7:0] n7963;
  wire [7:0] n7964;
  wire n7966;
  wire n7969;
  wire n7970;
  wire n7971;
  wire n7972;
  wire n7973;
  wire n7974;
  wire n7975;
  wire n7976;
  wire n7977;
  wire n7978;
  wire n7979;
  wire n7980;
  wire n7981;
  wire n7982;
  wire n7983;
  wire n7984;
  wire n7985;
  wire n7986;
  wire n7988;
  wire [3:0] n7989;
  wire n7990;
  wire [3:0] n7991;
  wire [3:0] n7992;
  wire [3:0] n7993;
  wire [7:0] n7996;
  wire n7997;
  wire [7:0] n7998;
  wire n7999;
  wire [7:0] n8001;
  wire n8002;
  wire n8005;
  wire [7:0] n8006;
  wire n8007;
  wire [7:0] n8008;
  wire n8009;
  wire [7:0] n8010;
  wire n8011;
  wire n8012;
  wire [7:0] n8013;
  wire n8014;
  wire n8015;
  wire [7:0] n8016;
  wire n8017;
  wire n8018;
  wire [7:0] n8019;
  wire n8020;
  wire n8021;
  wire [7:0] n8022;
  wire n8023;
  wire n8024;
  wire [7:0] n8025;
  wire n8026;
  wire n8027;
  wire [7:0] n8028;
  wire n8029;
  wire n8030;
  wire n8031;
  wire n8033;
  wire n8035;
  wire n8036;
  wire [7:0] n8037;
  wire n8038;
  wire n8040;
  wire n8045;
  wire n8046;
  wire [2:0] n8049;
  wire n8051;
  wire n8053;
  wire n8054;
  wire n8055;
  wire n8056;
  wire n8057;
  wire n8058;
  wire n8059;
  wire n8060;
  wire n8062;
  wire [7:0] n8063;
  wire n8065;
  wire [7:0] n8066;
  wire [7:0] n8067;
  wire n8069;
  wire [2:0] n8070;
  wire [6:0] n8071;
  wire n8072;
  wire n8073;
  wire n8075;
  wire [6:0] n8076;
  wire n8077;
  wire n8078;
  wire n8080;
  wire [6:0] n8081;
  wire n8082;
  wire n8083;
  wire n8085;
  wire [6:0] n8086;
  wire n8087;
  wire n8088;
  wire n8090;
  wire [6:0] n8091;
  wire n8093;
  wire n8095;
  wire [6:0] n8096;
  wire n8098;
  wire n8100;
  wire [6:0] n8101;
  wire n8102;
  wire n8103;
  wire n8105;
  wire [6:0] n8106;
  wire n8108;
  wire [6:0] n8109;
  reg n8110;
  wire n8111;
  wire n8112;
  wire n8113;
  wire n8114;
  reg n8115;
  wire [5:0] n8116;
  wire [5:0] n8117;
  wire [5:0] n8118;
  wire [5:0] n8119;
  wire [5:0] n8120;
  wire [5:0] n8121;
  wire [5:0] n8122;
  wire [5:0] n8123;
  reg [5:0] n8124;
  wire n8125;
  wire n8126;
  wire n8127;
  wire n8128;
  reg n8129;
  wire [7:0] n8132;
  wire n8133;
  wire [7:0] n8134;
  wire n8135;
  wire [7:0] n8136;
  wire n8137;
  wire [7:0] n8139;
  wire n8140;
  wire n8143;
  wire [7:0] n8144;
  wire n8145;
  wire [7:0] n8146;
  wire n8147;
  wire n8148;
  wire [7:0] n8149;
  wire n8150;
  wire n8151;
  wire [7:0] n8152;
  wire n8153;
  wire n8154;
  wire [7:0] n8155;
  wire n8156;
  wire n8157;
  wire [7:0] n8158;
  wire n8159;
  wire n8160;
  wire [7:0] n8161;
  wire n8162;
  wire n8163;
  wire [7:0] n8164;
  wire n8165;
  wire n8166;
  wire n8167;
  wire n8169;
  wire n8170;
  wire n8171;
  wire n8172;
  wire [1:0] n8173;
  wire n8174;
  wire [1:0] n8175;
  wire [1:0] n8176;
  wire n8178;
  wire [6:0] n8179;
  wire n8180;
  reg n8181;
  wire n8182;
  reg n8183;
  wire n8184;
  reg n8185;
  wire n8186;
  reg n8187;
  wire n8188;
  reg n8189;
  wire n8190;
  reg n8191;
  wire n8192;
  wire n8193;
  wire n8194;
  reg n8195;
  wire n8196;
  wire n8197;
  wire n8198;
  reg n8199;
  wire n8207;
  wire n8208;
  wire n8209;
  wire n8210;
  wire n8211;
  wire n8212;
  reg n8214;
  wire [2:0] n8215;
  wire [2:0] n8216;
  wire [2:0] n8217;
  wire [2:0] n8218;
  wire [2:0] n8219;
  wire [2:0] n8220;
  wire [2:0] n8221;
  reg [2:0] n8223;
  wire [2:0] n8224;
  wire [2:0] n8225;
  wire [2:0] n8226;
  wire [2:0] n8227;
  wire [2:0] n8228;
  wire [2:0] n8229;
  wire [2:0] n8230;
  reg [2:0] n8232;
  wire n8233;
  wire n8234;
  wire n8235;
  wire n8236;
  wire n8237;
  wire n8238;
  reg n8240;
  wire [7:0] n8248;
  wire [7:0] n8251;
  wire [7:0] n8252;
  assign q = n8248; //(module output)
  assign f_out = n8252; //(module output)
  /*# upstream/rtl/T80/T80_ALU.vhd:127:16 */
  assign usecarry = n7703; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:128:16 */
  assign carry7_v = n7750; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:129:16 */
  assign overflow_v = n7776; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:130:16 */
  assign halfcarry_v = n7728; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:131:16 */
  assign carry_v = n7772; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:132:16 */
  assign q_v = n8251; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:134:16 */
  assign bitmask = n7699; // (signal)
  /*# upstream/rtl/T80/T80_ALU.vhd:138:16 */
  assign n7675 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:138:58 */
  assign n7678 = n7675 == 3'b000;
  /*# upstream/rtl/T80/T80_ALU.vhd:139:94 */
  assign n7681 = n7675 == 3'b001;
  /*# upstream/rtl/T80/T80_ALU.vhd:140:94 */
  assign n7684 = n7675 == 3'b010;
  /*# upstream/rtl/T80/T80_ALU.vhd:141:94 */
  assign n7687 = n7675 == 3'b011;
  /*# upstream/rtl/T80/T80_ALU.vhd:142:94 */
  assign n7690 = n7675 == 3'b100;
  /*# upstream/rtl/T80/T80_ALU.vhd:143:94 */
  assign n7693 = n7675 == 3'b101;
  /*# upstream/rtl/T80/T80_ALU.vhd:144:94 */
  assign n7696 = n7675 == 3'b110;
  /*# upstream/rtl/T80/T80_ALU.vhd:138:9 */
  assign n7698 = {n7696, n7693, n7690, n7687, n7684, n7681, n7678};
  /*# upstream/rtl/T80/T80_ALU.vhd:138:9 */
  always @*
    case (n7698)
      7'b1000000: n7699 = 8'b01000000;
      7'b0100000: n7699 = 8'b00100000;
      7'b0010000: n7699 = 8'b00010000;
      7'b0001000: n7699 = 8'b00001000;
      7'b0000100: n7699 = 8'b00000100;
      7'b0000010: n7699 = 8'b00000010;
      7'b0000001: n7699 = 8'b00000001;
      default: n7699 = 8'b10000000;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:147:31 */
  assign n7700 = alu_op[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:147:21 */
  assign n7701 = ~n7700;
  /*# upstream/rtl/T80/T80_ALU.vhd:147:45 */
  assign n7702 = alu_op[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:147:35 */
  assign n7703 = n7701 & n7702;
  /*# upstream/rtl/T80/T80_ALU.vhd:148:20 */
  assign n7705 = busa[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:148:38 */
  assign n7706 = busb[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:148:58 */
  assign n7707 = alu_op[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:148:69 */
  assign n7708 = alu_op[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:148:95 */
  assign n7709 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:148:87 */
  assign n7710 = usecarry & n7709;
  /*# upstream/rtl/T80/T80_ALU.vhd:148:73 */
  assign n7711 = n7708 ^ n7710;
  /*# upstream/rtl/T80/T80_ALU.vhd:116:32 */
  assign n7716 = ~n7706;
  /*# upstream/rtl/T80/T80_ALU.vhd:115:17 */
  assign n7717 = n7707 ? n7716 : n7706;
  /*# upstream/rtl/T80/T80_ALU.vhd:121:39 */
  assign n7720 = {1'b0, n7705};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:43 */
  assign n7721 = {n7720, n7711};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:70 */
  assign n7723 = {1'b0, n7717};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:76 */
  assign n7725 = {n7723, 1'b1};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:55 */
  assign n7726 = n7721 + n7725;
  /*# upstream/rtl/T80/T80_ALU.vhd:122:31 */
  assign n7728 = n7726[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:123:46 */
  assign n7729 = n7726[4:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:149:20 */
  assign n7731 = busa[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:149:38 */
  assign n7732 = busb[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:149:58 */
  assign n7733 = alu_op[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:116:32 */
  assign n7738 = ~n7732;
  /*# upstream/rtl/T80/T80_ALU.vhd:115:17 */
  assign n7739 = n7733 ? n7738 : n7732;
  /*# upstream/rtl/T80/T80_ALU.vhd:121:39 */
  assign n7742 = {1'b0, n7731};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:43 */
  assign n7743 = {n7742, halfcarry_v};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:70 */
  assign n7745 = {1'b0, n7739};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:76 */
  assign n7747 = {n7745, 1'b1};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:55 */
  assign n7748 = n7743 + n7747;
  /*# upstream/rtl/T80/T80_ALU.vhd:122:31 */
  assign n7750 = n7748[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:123:46 */
  assign n7751 = n7748[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:150:20 */
  assign n7753 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:150:38 */
  assign n7754 = busb[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:150:58 */
  assign n7755 = alu_op[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:116:32 */
  assign n7760 = ~n7754;
  /*# upstream/rtl/T80/T80_ALU.vhd:115:17 */
  assign n7761 = n7755 ? n7760 : n7754;
  /*# upstream/rtl/T80/T80_ALU.vhd:121:39 */
  assign n7764 = {1'b0, n7753};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:43 */
  assign n7765 = {n7764, carry7_v};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:70 */
  assign n7767 = {1'b0, n7761};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:76 */
  assign n7769 = {n7767, 1'b1};
  /*# upstream/rtl/T80/T80_ALU.vhd:121:55 */
  assign n7770 = n7765 + n7769;
  /*# upstream/rtl/T80/T80_ALU.vhd:122:31 */
  assign n7772 = n7770[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:123:46 */
  assign n7773 = n7770[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:158:47 */
  assign n7776 = carry_v ^ carry7_v;
  /*# upstream/rtl/T80/T80_ALU.vhd:173:36 */
  assign n7784 = alu_op[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:174:25 */
  assign n7786 = n7784 == 3'b000;
  /*# upstream/rtl/T80/T80_ALU.vhd:174:36 */
  assign n7788 = n7784 == 3'b001;
  /*# upstream/rtl/T80/T80_ALU.vhd:174:36 */
  assign n7789 = n7786 | n7788;
  /*# upstream/rtl/T80/T80_ALU.vhd:182:50 */
  assign n7791 = ~carry_v;
  /*# upstream/rtl/T80/T80_ALU.vhd:183:50 */
  assign n7792 = ~halfcarry_v;
  /*# upstream/rtl/T80/T80_ALU.vhd:179:25 */
  assign n7794 = n7784 == 3'b010;
  /*# upstream/rtl/T80/T80_ALU.vhd:179:36 */
  assign n7796 = n7784 == 3'b011;
  /*# upstream/rtl/T80/T80_ALU.vhd:179:36 */
  assign n7797 = n7794 | n7796;
  /*# upstream/rtl/T80/T80_ALU.vhd:179:44 */
  assign n7799 = n7784 == 3'b111;
  /*# upstream/rtl/T80/T80_ALU.vhd:179:44 */
  assign n7800 = n7797 | n7799;
  /*# upstream/rtl/T80/T80_ALU.vhd:186:57 */
  assign n7801 = busa & busb;
  /*# upstream/rtl/T80/T80_ALU.vhd:185:25 */
  assign n7804 = n7784 == 3'b100;
  /*# upstream/rtl/T80/T80_ALU.vhd:189:57 */
  assign n7805 = busa ^ busb;
  /*# upstream/rtl/T80/T80_ALU.vhd:188:25 */
  assign n7808 = n7784 == 3'b101;
  /*# upstream/rtl/T80/T80_ALU.vhd:192:57 */
  assign n7809 = busa | busb;
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  assign n7811 = {n7808, n7804, n7800, n7789};
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  always @*
    case (n7811)
      4'b1000: n7812 = 1'b0;
      4'b0100: n7812 = 1'b0;
      4'b0010: n7812 = n7791;
      4'b0001: n7812 = carry_v;
      default: n7812 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  always @*
    case (n7811)
      4'b1000: n7813 = 1'b0;
      4'b0100: n7813 = 1'b0;
      4'b0010: n7813 = 1'b1;
      4'b0001: n7813 = 1'b0;
      default: n7813 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n7814 = f_in[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  always @*
    case (n7811)
      4'b1000: n7815 = n7814;
      4'b0100: n7815 = n7814;
      4'b0010: n7815 = overflow_v;
      4'b0001: n7815 = overflow_v;
      default: n7815 = n7814;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  always @*
    case (n7811)
      4'b1000: n7816 = 1'b0;
      4'b0100: n7816 = 1'b1;
      4'b0010: n7816 = n7792;
      4'b0001: n7816 = halfcarry_v;
      default: n7816 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  always @*
    case (n7811)
      4'b1000: n7817 = n7805;
      4'b0100: n7817 = n7801;
      4'b0010: n7817 = q_v;
      4'b0001: n7817 = q_v;
      default: n7817 = n7809;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:195:34 */
  assign n7818 = alu_op[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:195:47 */
  assign n7820 = n7818 == 3'b111;
  /*# upstream/rtl/T80/T80_ALU.vhd:196:54 */
  assign n7821 = busb[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:197:54 */
  assign n7822 = busb[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:199:53 */
  assign n7823 = n7817[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:200:53 */
  assign n7824 = n7817[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:195:25 */
  assign n7825 = n7820 ? n7821 : n7823;
  /*# upstream/rtl/T80/T80_ALU.vhd:195:25 */
  assign n7826 = n7820 ? n7822 : n7824;
  /*# upstream/rtl/T80/T80_ALU.vhd:202:44 */
  assign n7828 = n7817 == 8'b00000000;
  /*# upstream/rtl/T80/T80_ALU.vhd:205:62 */
  assign n7830 = f_in[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:204:33 */
  assign n7831 = z16 ? n7830 : 1'b1;
  /*# upstream/rtl/T80/T80_ALU.vhd:202:25 */
  assign n7833 = n7828 ? n7831 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:210:45 */
  assign n7834 = n7817[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:211:36 */
  assign n7835 = alu_op[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:212:25 */
  assign n7837 = n7835 == 3'b000;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:36 */
  assign n7839 = n7835 == 3'b001;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:36 */
  assign n7840 = n7837 | n7839;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:44 */
  assign n7842 = n7835 == 3'b010;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:44 */
  assign n7843 = n7840 | n7842;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:52 */
  assign n7845 = n7835 == 3'b011;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:52 */
  assign n7846 = n7843 | n7845;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:60 */
  assign n7848 = n7835 == 3'b111;
  /*# upstream/rtl/T80/T80_ALU.vhd:212:60 */
  assign n7849 = n7846 | n7848;
  /*# upstream/rtl/T80/T80_ALU.vhd:214:58 */
  assign n7850 = n7817[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:214:69 */
  assign n7851 = n7817[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:214:62 */
  assign n7852 = n7850 ^ n7851;
  /*# upstream/rtl/T80/T80_ALU.vhd:214:80 */
  assign n7853 = n7817[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:214:73 */
  assign n7854 = n7852 ^ n7853;
  /*# upstream/rtl/T80/T80_ALU.vhd:214:91 */
  assign n7855 = n7817[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:214:84 */
  assign n7856 = n7854 ^ n7855;
  /*# upstream/rtl/T80/T80_ALU.vhd:215:44 */
  assign n7857 = n7817[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:214:95 */
  assign n7858 = n7856 ^ n7857;
  /*# upstream/rtl/T80/T80_ALU.vhd:215:55 */
  assign n7859 = n7817[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:215:48 */
  assign n7860 = n7858 ^ n7859;
  /*# upstream/rtl/T80/T80_ALU.vhd:215:66 */
  assign n7861 = n7817[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:215:59 */
  assign n7862 = n7860 ^ n7861;
  /*# upstream/rtl/T80/T80_ALU.vhd:215:77 */
  assign n7863 = n7817[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:215:70 */
  assign n7864 = n7862 ^ n7863;
  /*# upstream/rtl/T80/T80_ALU.vhd:214:50 */
  assign n7865 = ~n7864;
  /*# upstream/rtl/T80/T80_ALU.vhd:211:25 */
  always @*
    case (n7849)
      1'b1: n7866 = n7815;
      default: n7866 = n7865;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:218:54 */
  assign n7867 = f_in[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:219:54 */
  assign n7868 = f_in[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:220:54 */
  assign n7869 = f_in[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:217:25 */
  assign n7870 = {n7867, n7868};
  /*# upstream/rtl/T80/T80_ALU.vhd:217:25 */
  assign n7871 = arith16 ? n7869 : n7866;
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n7872 = {n7834, n7833};
  /*# upstream/rtl/T80/T80_ALU.vhd:217:25 */
  assign n7873 = arith16 ? n7870 : n7872;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:17 */
  assign n7875 = alu_op == 4'b0000;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:29 */
  assign n7877 = alu_op == 4'b0001;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:29 */
  assign n7878 = n7875 | n7877;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:38 */
  assign n7880 = alu_op == 4'b0010;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:38 */
  assign n7881 = n7878 | n7880;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:48 */
  assign n7883 = alu_op == 4'b0011;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:48 */
  assign n7884 = n7881 | n7883;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:57 */
  assign n7886 = alu_op == 4'b0100;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:57 */
  assign n7887 = n7884 | n7886;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:66 */
  assign n7889 = alu_op == 4'b0101;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:66 */
  assign n7890 = n7887 | n7889;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:75 */
  assign n7892 = alu_op == 4'b0110;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:75 */
  assign n7893 = n7890 | n7892;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:84 */
  assign n7895 = alu_op == 4'b0111;
  /*# upstream/rtl/T80/T80_ALU.vhd:170:84 */
  assign n7896 = n7893 | n7895;
  /*# upstream/rtl/T80/T80_ALU.vhd:252:54 */
  assign n7897 = f_in[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:256:40 */
  assign n7900 = f_in[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:256:49 */
  assign n7901 = ~n7900;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7902 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:259:49 */
  assign n7903 = n7902[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:259:62 */
  assign n7905 = $unsigned(n7903) > $unsigned(4'b1001);
  /*# upstream/rtl/T80/T80_ALU.vhd:259:73 */
  assign n7906 = f_in[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:259:66 */
  assign n7907 = n7905 | n7906;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7908 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:260:58 */
  assign n7909 = n7908[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:260:71 */
  assign n7911 = $unsigned(n7909) > $unsigned(4'b1001);
  /*# upstream/rtl/T80/T80_ALU.vhd:260:49 */
  assign n7914 = n7911 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7915 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:265:64 */
  assign n7917 = n7915 + 9'b000000110;
  /*# upstream/rtl/T80/T80_ALU.vhd:259:41 */
  assign n7918 = n7907 ? n7914 : n7897;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7919 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:259:41 */
  assign n7920 = n7907 ? n7917 : n7919;
  /*# upstream/rtl/T80/T80_ALU.vhd:268:49 */
  assign n7921 = n7920[8:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:268:62 */
  assign n7923 = $unsigned(n7921) > $unsigned(5'b01001);
  /*# upstream/rtl/T80/T80_ALU.vhd:268:73 */
  assign n7924 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:268:66 */
  assign n7925 = n7923 | n7924;
  /*# upstream/rtl/T80/T80_ALU.vhd:269:64 */
  assign n7927 = n7920 + 9'b001100000;
  /*# upstream/rtl/T80/T80_ALU.vhd:268:41 */
  assign n7928 = n7925 ? n7927 : n7920;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7929 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:273:49 */
  assign n7930 = n7929[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:273:62 */
  assign n7932 = $unsigned(n7930) > $unsigned(4'b1001);
  /*# upstream/rtl/T80/T80_ALU.vhd:273:73 */
  assign n7933 = f_in[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:273:66 */
  assign n7934 = n7932 | n7933;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7935 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:274:57 */
  assign n7936 = n7935[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:274:70 */
  assign n7938 = $unsigned(n7936) > $unsigned(4'b0101);
  /*# upstream/rtl/T80/T80_ALU.vhd:273:41 */
  assign n7940 = n7945 ? 1'b0 : n7897;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7941 = {1'b0, busa};
  /*# upstream/rtl/T80/T80_ALU.vhd:277:75 */
  assign n7942 = n7941[7:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:277:88 */
  assign n7944 = n7942 - 8'b00000110;
  /*# upstream/rtl/T80/T80_ALU.vhd:273:41 */
  assign n7945 = n7938 & n7934;
  /*# upstream/rtl/T80/T80_ALU.vhd:273:41 */
  assign n7946 = n7934 ? n7944 : busa;
  /*# upstream/rtl/T80/T80_ALU.vhd:279:59 */
  assign n7948 = $unsigned(busa) > $unsigned(8'b10011001);
  /*# upstream/rtl/T80/T80_ALU.vhd:279:72 */
  assign n7949 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:279:65 */
  assign n7950 = n7948 | n7949;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7951 = {1'b0, n7946};
  /*# upstream/rtl/T80/T80_ALU.vhd:280:64 */
  assign n7953 = n7951 - 9'b101100000;
  /*# upstream/rtl/T80/T80_ALU.vhd:164:26 */
  assign n7954 = {1'b0, n7946};
  /*# upstream/rtl/T80/T80_ALU.vhd:279:41 */
  assign n7955 = n7950 ? n7953 : n7954;
  /*# upstream/rtl/T80/T80_ALU.vhd:256:33 */
  assign n7956 = n7901 ? n7918 : n7940;
  /*# upstream/rtl/T80/T80_ALU.vhd:256:33 */
  assign n7957 = n7901 ? n7928 : n7955;
  /*# upstream/rtl/T80/T80_ALU.vhd:284:47 */
  assign n7958 = n7957[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:285:47 */
  assign n7959 = n7957[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:286:46 */
  assign n7960 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:286:63 */
  assign n7961 = n7957[8]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:286:55 */
  assign n7962 = n7960 | n7961;
  /*# upstream/rtl/T80/T80_ALU.vhd:287:54 */
  assign n7963 = n7957[7:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:288:33 */
  assign n7964 = n7957[7:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:288:46 */
  assign n7966 = n7964 == 8'b00000000;
  /*# upstream/rtl/T80/T80_ALU.vhd:288:25 */
  assign n7969 = n7966 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:293:47 */
  assign n7970 = n7957[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:52 */
  assign n7971 = n7957[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:65 */
  assign n7972 = n7957[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:56 */
  assign n7973 = n7971 ^ n7972;
  /*# upstream/rtl/T80/T80_ALU.vhd:294:78 */
  assign n7974 = n7957[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:69 */
  assign n7975 = n7973 ^ n7974;
  /*# upstream/rtl/T80/T80_ALU.vhd:294:91 */
  assign n7976 = n7957[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:82 */
  assign n7977 = n7975 ^ n7976;
  /*# upstream/rtl/T80/T80_ALU.vhd:295:38 */
  assign n7978 = n7957[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:294:95 */
  assign n7979 = n7977 ^ n7978;
  /*# upstream/rtl/T80/T80_ALU.vhd:295:51 */
  assign n7980 = n7957[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:295:42 */
  assign n7981 = n7979 ^ n7980;
  /*# upstream/rtl/T80/T80_ALU.vhd:295:64 */
  assign n7982 = n7957[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:295:55 */
  assign n7983 = n7981 ^ n7982;
  /*# upstream/rtl/T80/T80_ALU.vhd:295:77 */
  assign n7984 = n7957[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:295:68 */
  assign n7985 = n7983 ^ n7984;
  /*# upstream/rtl/T80/T80_ALU.vhd:294:42 */
  assign n7986 = ~n7985;
  /*# upstream/rtl/T80/T80_ALU.vhd:222:17 */
  assign n7988 = alu_op == 4'b1100;
  /*# upstream/rtl/T80/T80_ALU.vhd:298:48 */
  assign n7989 = busa[7:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:299:34 */
  assign n7990 = alu_op[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:300:56 */
  assign n7991 = busb[7:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:302:56 */
  assign n7992 = busb[3:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:299:25 */
  assign n7993 = n7990 ? n7991 : n7992;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n7996 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:306:45 */
  assign n7997 = n7996[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n7998 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:307:45 */
  assign n7999 = n7998[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8001 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:308:44 */
  assign n8002 = n8001 == 8'b00000000;
  /*# upstream/rtl/T80/T80_ALU.vhd:308:25 */
  assign n8005 = n8002 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8006 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:313:45 */
  assign n8007 = n8006[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8008 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:314:50 */
  assign n8009 = n8008[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8010 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:314:61 */
  assign n8011 = n8010[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:314:54 */
  assign n8012 = n8009 ^ n8011;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8013 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:314:72 */
  assign n8014 = n8013[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:314:65 */
  assign n8015 = n8012 ^ n8014;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8016 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:314:83 */
  assign n8017 = n8016[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:314:76 */
  assign n8018 = n8015 ^ n8017;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8019 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:315:36 */
  assign n8020 = n8019[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:314:87 */
  assign n8021 = n8018 ^ n8020;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8022 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:315:47 */
  assign n8023 = n8022[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:315:40 */
  assign n8024 = n8021 ^ n8023;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8025 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:315:58 */
  assign n8026 = n8025[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:315:51 */
  assign n8027 = n8024 ^ n8026;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8028 = {n7989, n7993};
  /*# upstream/rtl/T80/T80_ALU.vhd:315:69 */
  assign n8029 = n8028[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:315:62 */
  assign n8030 = n8027 ^ n8029;
  /*# upstream/rtl/T80/T80_ALU.vhd:314:42 */
  assign n8031 = ~n8030;
  /*# upstream/rtl/T80/T80_ALU.vhd:296:17 */
  assign n8033 = alu_op == 4'b1101;
  /*# upstream/rtl/T80/T80_ALU.vhd:296:29 */
  assign n8035 = alu_op == 4'b1110;
  /*# upstream/rtl/T80/T80_ALU.vhd:296:29 */
  assign n8036 = n8033 | n8035;
  /*# upstream/rtl/T80/T80_ALU.vhd:318:49 */
  assign n8037 = busb & bitmask;
  /*# upstream/rtl/T80/T80_ALU.vhd:319:45 */
  assign n8038 = n8037[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:320:44 */
  assign n8040 = n8037 == 8'b00000000;
  /*# upstream/rtl/T80/T80_ALU.vhd:320:25 */
  assign n8045 = n8040 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:320:25 */
  assign n8046 = n8040 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:329:30 */
  assign n8049 = ir[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:329:43 */
  assign n8051 = n8049 == 3'b110;
  /*# upstream/rtl/T80/T80_ALU.vhd:329:63 */
  assign n8053 = xy_state != 2'b00;
  /*# upstream/rtl/T80/T80_ALU.vhd:329:51 */
  assign n8054 = n8051 | n8053;
  /*# upstream/rtl/T80/T80_ALU.vhd:330:52 */
  assign n8055 = wz[11]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:331:52 */
  assign n8056 = wz[13]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:333:54 */
  assign n8057 = busb[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:334:54 */
  assign n8058 = busb[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:329:25 */
  assign n8059 = n8054 ? n8055 : n8057;
  /*# upstream/rtl/T80/T80_ALU.vhd:329:25 */
  assign n8060 = n8054 ? n8056 : n8058;
  /*# upstream/rtl/T80/T80_ALU.vhd:316:17 */
  assign n8062 = alu_op == 4'b1001;
  /*# upstream/rtl/T80/T80_ALU.vhd:338:49 */
  assign n8063 = busb | bitmask;
  /*# upstream/rtl/T80/T80_ALU.vhd:336:17 */
  assign n8065 = alu_op == 4'b1010;
  /*# upstream/rtl/T80/T80_ALU.vhd:341:53 */
  assign n8066 = ~bitmask;
  /*# upstream/rtl/T80/T80_ALU.vhd:341:49 */
  assign n8067 = busb & n8066;
  /*# upstream/rtl/T80/T80_ALU.vhd:339:17 */
  assign n8069 = alu_op == 4'b1011;
  /*# upstream/rtl/T80/T80_ALU.vhd:344:32 */
  assign n8070 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:346:56 */
  assign n8071 = busa[6:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:347:47 */
  assign n8072 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:348:54 */
  assign n8073 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:345:25 */
  assign n8075 = n8070 == 3'b000;
  /*# upstream/rtl/T80/T80_ALU.vhd:350:56 */
  assign n8076 = busa[6:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:351:47 */
  assign n8077 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:352:54 */
  assign n8078 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:349:25 */
  assign n8080 = n8070 == 3'b010;
  /*# upstream/rtl/T80/T80_ALU.vhd:354:56 */
  assign n8081 = busa[7:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:355:47 */
  assign n8082 = busa[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:356:54 */
  assign n8083 = busa[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:353:25 */
  assign n8085 = n8070 == 3'b001;
  /*# upstream/rtl/T80/T80_ALU.vhd:358:56 */
  assign n8086 = busa[7:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:359:47 */
  assign n8087 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:360:54 */
  assign n8088 = busa[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:357:25 */
  assign n8090 = n8070 == 3'b011;
  /*# upstream/rtl/T80/T80_ALU.vhd:362:56 */
  assign n8091 = busa[6:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:364:54 */
  assign n8093 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:361:25 */
  assign n8095 = n8070 == 3'b100;
  /*# upstream/rtl/T80/T80_ALU.vhd:371:64 */
  assign n8096 = busa[6:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:373:62 */
  assign n8098 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:365:25 */
  assign n8100 = n8070 == 3'b110;
  /*# upstream/rtl/T80/T80_ALU.vhd:376:56 */
  assign n8101 = busa[7:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:377:47 */
  assign n8102 = busa[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:378:54 */
  assign n8103 = busa[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:375:25 */
  assign n8105 = n8070 == 3'b101;
  /*# upstream/rtl/T80/T80_ALU.vhd:380:56 */
  assign n8106 = busa[7:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:382:54 */
  assign n8108 = busa[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  assign n8109 = {n8105, n8100, n8095, n8090, n8085, n8080, n8075};
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  always @*
    case (n8109)
      7'b1000000: n8110 = n8103;
      7'b0100000: n8110 = n8098;
      7'b0010000: n8110 = n8093;
      7'b0001000: n8110 = n8088;
      7'b0000100: n8110 = n8083;
      7'b0000010: n8110 = n8078;
      7'b0000001: n8110 = n8073;
      default: n8110 = n8108;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:354:56 */
  assign n8111 = n8081[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:358:56 */
  assign n8112 = n8086[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:376:56 */
  assign n8113 = n8101[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:380:56 */
  assign n8114 = n8106[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  always @*
    case (n8109)
      7'b1000000: n8115 = n8113;
      7'b0100000: n8115 = 1'b1;
      7'b0010000: n8115 = 1'b0;
      7'b0001000: n8115 = n8112;
      7'b0000100: n8115 = n8111;
      7'b0000010: n8115 = n8077;
      7'b0000001: n8115 = n8072;
      default: n8115 = n8114;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:346:56 */
  assign n8116 = n8071[5:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:350:56 */
  assign n8117 = n8076[5:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:354:56 */
  assign n8118 = n8081[6:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:358:56 */
  assign n8119 = n8086[6:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:362:56 */
  assign n8120 = n8091[5:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:371:64 */
  assign n8121 = n8096[5:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:376:56 */
  assign n8122 = n8101[6:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:380:56 */
  assign n8123 = n8106[6:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  always @*
    case (n8109)
      7'b1000000: n8124 = n8122;
      7'b0100000: n8124 = n8121;
      7'b0010000: n8124 = n8120;
      7'b0001000: n8124 = n8119;
      7'b0000100: n8124 = n8118;
      7'b0000010: n8124 = n8117;
      7'b0000001: n8124 = n8116;
      default: n8124 = n8123;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:346:56 */
  assign n8125 = n8071[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:350:56 */
  assign n8126 = n8076[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:362:56 */
  assign n8127 = n8091[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:371:64 */
  assign n8128 = n8096[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  always @*
    case (n8109)
      7'b1000000: n8129 = n8102;
      7'b0100000: n8129 = n8128;
      7'b0010000: n8129 = n8127;
      7'b0001000: n8129 = n8087;
      7'b0000100: n8129 = n8082;
      7'b0000010: n8129 = n8126;
      7'b0000001: n8129 = n8125;
      default: n8129 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8132 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:386:45 */
  assign n8133 = n8132[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8134 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:387:45 */
  assign n8135 = n8134[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8136 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:388:45 */
  assign n8137 = n8136[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8139 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:389:44 */
  assign n8140 = n8139 == 8'b00000000;
  /*# upstream/rtl/T80/T80_ALU.vhd:389:25 */
  assign n8143 = n8140 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8144 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:394:50 */
  assign n8145 = n8144[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8146 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:394:61 */
  assign n8147 = n8146[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:394:54 */
  assign n8148 = n8145 ^ n8147;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8149 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:394:72 */
  assign n8150 = n8149[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:394:65 */
  assign n8151 = n8148 ^ n8150;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8152 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:394:83 */
  assign n8153 = n8152[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:394:76 */
  assign n8154 = n8151 ^ n8153;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8155 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:395:36 */
  assign n8156 = n8155[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:394:87 */
  assign n8157 = n8154 ^ n8156;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8158 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:395:47 */
  assign n8159 = n8158[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:395:40 */
  assign n8160 = n8157 ^ n8159;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8161 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:395:58 */
  assign n8162 = n8161[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:395:51 */
  assign n8163 = n8160 ^ n8162;
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8164 = {n8129, n8124, n8115};
  /*# upstream/rtl/T80/T80_ALU.vhd:395:69 */
  assign n8165 = n8164[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:395:62 */
  assign n8166 = n8163 ^ n8165;
  /*# upstream/rtl/T80/T80_ALU.vhd:394:42 */
  assign n8167 = ~n8166;
  /*# upstream/rtl/T80/T80_ALU.vhd:396:33 */
  assign n8169 = iset == 2'b00;
  /*# upstream/rtl/T80/T80_ALU.vhd:397:54 */
  assign n8170 = f_in[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:398:54 */
  assign n8171 = f_in[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:399:54 */
  assign n8172 = f_in[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:396:25 */
  assign n8173 = {n8171, n8172};
  /*# upstream/rtl/T80/T80_ALU.vhd:396:25 */
  assign n8174 = n8169 ? n8170 : n8167;
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8175 = {n8137, n8143};
  /*# upstream/rtl/T80/T80_ALU.vhd:396:25 */
  assign n8176 = n8169 ? n8173 : n8175;
  /*# upstream/rtl/T80/T80_ALU.vhd:342:17 */
  assign n8178 = alu_op == 4'b1000;
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  assign n8179 = {n8178, n8069, n8065, n8062, n8036, n7988, n7896};
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8180 = f_in[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8181 = n8110;
      7'b0100000: n8181 = n8180;
      7'b0010000: n8181 = n8180;
      7'b0001000: n8181 = n8180;
      7'b0000100: n8181 = n8180;
      7'b0000010: n8181 = n7962;
      7'b0000001: n8181 = n7812;
      default: n8181 = n8180;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8182 = f_in[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8183 = 1'b0;
      7'b0100000: n8183 = n8182;
      7'b0010000: n8183 = n8182;
      7'b0001000: n8183 = 1'b0;
      7'b0000100: n8183 = 1'b0;
      7'b0000010: n8183 = n8182;
      7'b0000001: n8183 = n7813;
      default: n8183 = n8182;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8184 = f_in[2]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8185 = n8174;
      7'b0100000: n8185 = n8184;
      7'b0010000: n8185 = n8184;
      7'b0001000: n8185 = n8045;
      7'b0000100: n8185 = n8031;
      7'b0000010: n8185 = n7986;
      7'b0000001: n8185 = n7871;
      default: n8185 = n8184;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8186 = f_in[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8187 = n8133;
      7'b0100000: n8187 = n8186;
      7'b0010000: n8187 = n8186;
      7'b0001000: n8187 = n8059;
      7'b0000100: n8187 = n7997;
      7'b0000010: n8187 = n7958;
      7'b0000001: n8187 = n7825;
      default: n8187 = n8186;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8188 = f_in[4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8189 = 1'b0;
      7'b0100000: n8189 = n8188;
      7'b0010000: n8189 = n8188;
      7'b0001000: n8189 = 1'b1;
      7'b0000100: n8189 = 1'b0;
      7'b0000010: n8189 = n7956;
      7'b0000001: n8189 = n7816;
      default: n8189 = n8188;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8190 = f_in[5]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8191 = n8135;
      7'b0100000: n8191 = n8190;
      7'b0010000: n8191 = n8190;
      7'b0001000: n8191 = n8060;
      7'b0000100: n8191 = n7999;
      7'b0000010: n8191 = n7959;
      7'b0000001: n8191 = n7826;
      default: n8191 = n8190;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:217:25 */
  assign n8192 = n7873[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:396:25 */
  assign n8193 = n8176[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8194 = f_in[6]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8195 = n8193;
      7'b0100000: n8195 = n8194;
      7'b0010000: n8195 = n8194;
      7'b0001000: n8195 = n8046;
      7'b0000100: n8195 = n8005;
      7'b0000010: n8195 = n7969;
      7'b0000001: n8195 = n8192;
      default: n8195 = n8194;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:217:25 */
  assign n8196 = n7873[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:396:25 */
  assign n8197 = n8176[1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8198 = f_in[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8199 = n8197;
      7'b0100000: n8199 = n8198;
      7'b0010000: n8199 = n8198;
      7'b0001000: n8199 = n8038;
      7'b0000100: n8199 = n8007;
      7'b0000010: n8199 = n7970;
      7'b0000001: n8199 = n8196;
      default: n8199 = n8198;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  assign n8207 = n7817[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:287:54 */
  assign n8208 = n7963[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:299:25 */
  assign n8209 = n7993[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:318:49 */
  assign n8210 = n8037[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:338:49 */
  assign n8211 = n8063[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:341:49 */
  assign n8212 = n8067[0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8214 = n8115;
      7'b0100000: n8214 = n8212;
      7'b0010000: n8214 = n8211;
      7'b0001000: n8214 = n8210;
      7'b0000100: n8214 = n8209;
      7'b0000010: n8214 = n8208;
      7'b0000001: n8214 = n8207;
      default: n8214 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  assign n8215 = n7817[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:287:54 */
  assign n8216 = n7963[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:299:25 */
  assign n8217 = n7993[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:318:49 */
  assign n8218 = n8037[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:338:49 */
  assign n8219 = n8063[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:341:49 */
  assign n8220 = n8067[3:1]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  assign n8221 = n8124[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8223 = n8221;
      7'b0100000: n8223 = n8220;
      7'b0010000: n8223 = n8219;
      7'b0001000: n8223 = n8218;
      7'b0000100: n8223 = n8217;
      7'b0000010: n8223 = n8216;
      7'b0000001: n8223 = n8215;
      default: n8223 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  assign n8224 = n7817[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:287:54 */
  assign n8225 = n7963[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:298:48 */
  assign n8226 = n7989[2:0]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:318:49 */
  assign n8227 = n8037[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:338:49 */
  assign n8228 = n8063[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:341:49 */
  assign n8229 = n8067[6:4]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:344:25 */
  assign n8230 = n8124[5:3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8232 = n8230;
      7'b0100000: n8232 = n8229;
      7'b0010000: n8232 = n8228;
      7'b0001000: n8232 = n8227;
      7'b0000100: n8232 = n8226;
      7'b0000010: n8232 = n8225;
      7'b0000001: n8232 = n8224;
      default: n8232 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:173:25 */
  assign n8233 = n7817[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:287:54 */
  assign n8234 = n7963[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:298:48 */
  assign n8235 = n7989[3]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:318:49 */
  assign n8236 = n8037[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:338:49 */
  assign n8237 = n8063[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:341:49 */
  assign n8238 = n8067[7]; // extract
  /*# upstream/rtl/T80/T80_ALU.vhd:169:17 */
  always @*
    case (n8179)
      7'b1000000: n8240 = n8129;
      7'b0100000: n8240 = n8238;
      7'b0010000: n8240 = n8237;
      7'b0001000: n8240 = n8236;
      7'b0000100: n8240 = n8235;
      7'b0000010: n8240 = n8234;
      7'b0000001: n8240 = n8233;
      default: n8240 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_ALU.vhd:163:26 */
  assign n8248 = {n8240, n8232, n8223, n8214};
  /*# upstream/rtl/T80/T80_ALU.vhd:132:16 */
  assign n8251 = {n7773, n7751, n7729};
  /*# upstream/rtl/T80/T80_ALU.vhd:99:17 */
  assign n8252 = {n8199, n8195, n8191, n8189, n8187, n8185, n8183, n8181};
endmodule

module t80_mcode_Brtl_0_0_1_2_3_4_5_6_7
  (input  [7:0] ir,
   input  [1:0] iset,
   input  [2:0] mcycle,
   input  [7:0] f,
   input  nmicycle,
   input  intcycle,
   input  [1:0] xy_state,
   output [2:0] mcycles,
   output [2:0] tstates,
   output [1:0] prefix,
   output inc_pc,
   output inc_wz,
   output [3:0] incdec_16,
   output read_to_reg,
   output read_to_acc,
   output [3:0] set_busa_to,
   output [3:0] set_busb_to,
   output [3:0] alu_op,
   output save_alu,
   output rot_akku,
   output preservec,
   output arith16,
   output [2:0] set_addr_to,
   output iorq,
   output jump,
   output jumpe,
   output jumpxy,
   output call,
   output rstp,
   output ldz,
   output ldw,
   output ldsphl,
   output ldhlsp,
   output addspdd,
   output [2:0] special_ld,
   output exchangedh,
   output exchangerp,
   output exchangeaf,
   output exchangers,
   output exchangewh,
   output i_djnz,
   output i_cpl,
   output i_ccf,
   output i_scf,
   output i_retn,
   output i_bt,
   output i_bc,
   output i_btr,
   output i_rld,
   output i_rrd,
   output i_inrc,
   output i_mulub,
   output i_mulu,
   output [1:0] setwz,
   output setdi,
   output setei,
   output [1:0] imode,
   output halt,
   output noread,
   output write,
   input  r800_mode,
   output no_pc,
   output xybit_undoc);
  wire [2:0] n2475;
  wire [2:0] n2476;
  wire [1:0] n2477;
  wire n2479;
  wire [2:0] n2482;
  wire [2:0] n2483;
  wire [3:0] n2485;
  wire n2487;
  wire n2489;
  wire n2490;
  wire n2492;
  wire n2493;
  wire n2495;
  wire n2496;
  wire n2498;
  wire n2499;
  wire n2501;
  wire n2502;
  wire n2504;
  wire n2505;
  wire n2507;
  wire n2508;
  wire n2510;
  wire n2511;
  wire n2513;
  wire n2514;
  wire n2516;
  wire n2517;
  wire n2519;
  wire n2520;
  wire n2522;
  wire n2523;
  wire n2525;
  wire n2526;
  wire n2528;
  wire n2529;
  wire n2531;
  wire n2532;
  wire n2534;
  wire n2535;
  wire n2537;
  wire n2538;
  wire n2540;
  wire n2541;
  wire n2543;
  wire n2544;
  wire n2546;
  wire n2547;
  wire n2549;
  wire n2550;
  wire n2552;
  wire n2553;
  wire n2555;
  wire n2556;
  wire n2558;
  wire n2559;
  wire n2561;
  wire n2562;
  wire n2564;
  wire n2565;
  wire n2567;
  wire n2568;
  wire n2570;
  wire n2571;
  wire n2573;
  wire n2574;
  wire n2576;
  wire n2577;
  wire n2579;
  wire n2580;
  wire n2582;
  wire n2583;
  wire n2585;
  wire n2586;
  wire n2588;
  wire n2589;
  wire n2591;
  wire n2592;
  wire n2594;
  wire n2595;
  wire n2597;
  wire n2598;
  wire n2600;
  wire n2601;
  wire n2603;
  wire n2604;
  wire n2606;
  wire n2607;
  wire n2609;
  wire n2610;
  wire n2612;
  wire n2613;
  wire n2615;
  wire n2616;
  wire n2618;
  wire n2619;
  wire n2621;
  wire n2622;
  wire n2624;
  wire n2625;
  wire n2627;
  wire n2628;
  wire n2630;
  wire n2631;
  wire [30:0] n2632;
  wire n2634;
  reg n2637;
  reg n2640;
  reg [2:0] n2642;
  wire n2644;
  wire n2646;
  wire n2647;
  wire n2649;
  wire n2650;
  wire n2652;
  wire n2653;
  wire n2655;
  wire n2656;
  wire n2658;
  wire n2659;
  wire n2661;
  wire n2662;
  wire [30:0] n2663;
  wire n2665;
  wire n2667;
  wire [1:0] n2668;
  reg n2671;
  reg [2:0] n2673;
  reg [2:0] n2676;
  wire n2678;
  wire n2680;
  wire n2681;
  wire n2683;
  wire n2684;
  wire n2686;
  wire n2687;
  wire n2689;
  wire n2690;
  wire n2692;
  wire n2693;
  wire n2695;
  wire n2696;
  wire [30:0] n2697;
  wire n2700;
  wire n2702;
  wire [1:0] n2703;
  reg [2:0] n2705;
  reg n2707;
  reg [2:0] n2710;
  reg n2713;
  wire n2715;
  wire n2717;
  wire n2718;
  wire n2720;
  wire n2721;
  wire n2723;
  wire n2724;
  wire n2726;
  wire n2727;
  wire n2729;
  wire n2730;
  wire n2732;
  wire n2733;
  wire [30:0] n2734;
  wire n2737;
  wire n2739;
  wire [1:0] n2740;
  reg n2743;
  reg [2:0] n2745;
  reg n2747;
  reg [2:0] n2750;
  reg n2753;
  wire n2755;
  wire [30:0] n2756;
  wire n2758;
  wire n2760;
  wire [1:0] n2761;
  reg n2764;
  reg [2:0] n2767;
  wire n2769;
  wire [30:0] n2770;
  wire n2772;
  wire n2774;
  wire [1:0] n2775;
  reg n2778;
  reg [2:0] n2781;
  wire n2783;
  wire [30:0] n2784;
  wire n2786;
  wire n2788;
  wire n2790;
  wire [2:0] n2791;
  reg n2795;
  reg n2798;
  reg [2:0] n2801;
  reg n2804;
  wire n2806;
  wire [30:0] n2807;
  wire n2809;
  wire n2811;
  wire [1:0] n2812;
  reg [3:0] n2815;
  reg [2:0] n2818;
  reg [1:0] n2821;
  reg n2824;
  wire n2826;
  wire [30:0] n2827;
  wire n2829;
  wire n2831;
  wire [1:0] n2832;
  reg [3:0] n2835;
  reg [2:0] n2838;
  reg [1:0] n2841;
  reg n2844;
  wire n2846;
  wire [30:0] n2847;
  wire n2849;
  wire n2851;
  wire n2853;
  wire [2:0] n2854;
  reg n2858;
  reg [3:0] n2861;
  reg [2:0] n2864;
  reg n2867;
  reg [1:0] n2870;
  reg n2873;
  wire n2875;
  wire [30:0] n2876;
  wire n2878;
  wire [2:0] n2880;
  wire [2:0] n2882;
  wire n2885;
  wire n2887;
  wire n2889;
  wire [2:0] n2891;
  wire [2:0] n2893;
  wire n2896;
  wire n2898;
  wire [1:0] n2899;
  reg n2903;
  reg n2907;
  reg [2:0] n2909;
  reg n2911;
  wire n2913;
  wire n2915;
  wire n2916;
  wire n2918;
  wire n2919;
  wire n2921;
  wire n2922;
  wire [30:0] n2923;
  wire n2925;
  wire n2927;
  wire n2930;
  wire n2933;
  wire [3:0] n2934;
  reg n2938;
  reg n2941;
  reg n2945;
  reg [2:0] n2947;
  reg [2:0] n2951;
  reg n2954;
  reg n2957;
  wire n2959;
  wire [30:0] n2960;
  wire n2962;
  wire n2964;
  wire n2966;
  wire n2968;
  wire [3:0] n2969;
  reg n2973;
  reg n2976;
  reg [3:0] n2980;
  reg [2:0] n2984;
  reg n2987;
  reg n2990;
  reg n2994;
  wire n2996;
  wire n2998;
  wire [30:0] n2999;
  wire n3001;
  wire [3:0] n3004;
  wire [3:0] n3006;
  wire n3008;
  wire n3010;
  wire [3:0] n3013;
  wire [3:0] n3015;
  wire n3017;
  wire n3019;
  wire [2:0] n3020;
  reg [2:0] n3022;
  reg [3:0] n3026;
  reg [3:0] n3028;
  reg [2:0] n3032;
  reg n3036;
  wire n3038;
  wire n3040;
  wire n3041;
  wire n3043;
  wire n3044;
  wire n3046;
  wire n3047;
  wire [30:0] n3048;
  wire n3050;
  wire n3052;
  wire [2:0] n3054;
  wire [2:0] n3056;
  wire n3059;
  wire n3061;
  wire n3063;
  wire [2:0] n3065;
  wire [2:0] n3067;
  wire n3070;
  wire n3072;
  wire [2:0] n3073;
  reg [3:0] n3077;
  reg n3081;
  reg [2:0] n3083;
  reg n3085;
  reg [2:0] n3089;
  wire n3091;
  wire n3093;
  wire n3094;
  wire n3096;
  wire n3097;
  wire n3099;
  wire n3100;
  wire n3102;
  wire n3104;
  wire n3106;
  wire [30:0] n3107;
  wire n3109;
  wire n3111;
  wire n3113;
  wire n3115;
  wire n3117;
  wire [4:0] n3118;
  reg [2:0] n3121;
  reg [3:0] n3125;
  reg [3:0] n3129;
  reg [2:0] n3135;
  reg n3138;
  reg n3141;
  reg n3144;
  reg n3148;
  wire n3150;
  wire n3153;
  wire n3155;
  wire n3156;
  wire n3158;
  wire n3159;
  wire n3161;
  wire n3162;
  wire n3164;
  wire n3165;
  wire n3167;
  wire n3168;
  wire n3170;
  wire n3171;
  wire n3173;
  wire n3174;
  wire n3176;
  wire n3177;
  wire n3179;
  wire n3180;
  wire n3182;
  wire n3183;
  wire n3185;
  wire n3186;
  wire n3188;
  wire n3189;
  wire n3191;
  wire n3192;
  wire n3194;
  wire n3195;
  wire n3197;
  wire n3198;
  wire n3200;
  wire n3201;
  wire n3203;
  wire n3204;
  wire n3206;
  wire n3207;
  wire n3209;
  wire n3210;
  wire n3212;
  wire n3213;
  wire n3215;
  wire n3216;
  wire n3218;
  wire n3219;
  wire n3221;
  wire n3222;
  wire n3224;
  wire n3225;
  wire n3227;
  wire n3228;
  wire n3230;
  wire n3231;
  wire n3233;
  wire n3234;
  wire n3236;
  wire n3237;
  wire n3239;
  wire n3240;
  wire n3242;
  wire n3243;
  wire n3245;
  wire n3246;
  wire n3248;
  wire n3249;
  wire n3251;
  wire n3252;
  wire n3254;
  wire n3255;
  wire n3257;
  wire n3258;
  wire n3260;
  wire n3261;
  wire n3263;
  wire n3264;
  wire n3266;
  wire n3267;
  wire n3269;
  wire n3270;
  wire n3272;
  wire n3273;
  wire n3275;
  wire n3276;
  wire n3278;
  wire n3279;
  wire n3281;
  wire n3282;
  wire n3284;
  wire n3285;
  wire n3287;
  wire n3288;
  wire n3290;
  wire n3291;
  wire n3293;
  wire n3294;
  wire n3296;
  wire n3297;
  wire n3299;
  wire n3300;
  wire n3302;
  wire n3303;
  wire n3305;
  wire n3306;
  wire n3308;
  wire n3309;
  wire n3311;
  wire n3312;
  wire n3314;
  wire n3315;
  wire n3317;
  wire n3318;
  wire [30:0] n3319;
  wire n3321;
  wire n3324;
  wire [1:0] n3325;
  reg n3328;
  reg [2:0] n3330;
  reg [2:0] n3332;
  reg n3335;
  reg [2:0] n3338;
  wire n3340;
  wire n3342;
  wire n3343;
  wire n3345;
  wire n3346;
  wire n3348;
  wire n3349;
  wire n3351;
  wire n3352;
  wire n3354;
  wire n3355;
  wire n3357;
  wire n3358;
  wire n3360;
  wire n3361;
  wire n3363;
  wire n3367;
  wire n3370;
  wire [2:0] n3372;
  wire [2:0] n3374;
  wire n3377;
  wire n3379;
  wire n3381;
  wire n3382;
  wire n3384;
  wire n3385;
  wire n3387;
  wire n3388;
  wire n3390;
  wire n3391;
  wire n3393;
  wire n3394;
  wire n3396;
  wire n3397;
  wire n3399;
  wire n3400;
  wire n3402;
  wire n3404;
  wire n3405;
  wire n3407;
  wire n3408;
  wire n3410;
  wire n3411;
  wire n3413;
  wire n3414;
  wire n3416;
  wire n3417;
  wire n3419;
  wire n3420;
  wire [30:0] n3421;
  wire n3423;
  wire n3425;
  wire n3427;
  wire [2:0] n3428;
  reg [2:0] n3430;
  reg n3433;
  reg [2:0] n3435;
  reg [3:0] n3438;
  reg [3:0] n3440;
  reg n3443;
  reg n3446;
  reg [2:0] n3450;
  reg n3453;
  wire n3455;
  wire n3457;
  wire n3459;
  wire n3460;
  wire n3462;
  wire n3463;
  wire n3465;
  wire n3466;
  wire n3468;
  wire n3469;
  wire n3471;
  wire n3472;
  wire n3474;
  wire n3475;
  wire [30:0] n3476;
  wire n3478;
  wire n3480;
  wire n3482;
  wire [2:0] n3483;
  reg [2:0] n3485;
  reg n3488;
  reg [2:0] n3490;
  reg [3:0] n3493;
  reg [3:0] n3495;
  reg n3498;
  reg n3501;
  reg [2:0] n3505;
  reg n3508;
  wire n3510;
  wire n3513;
  wire n3515;
  wire n3517;
  wire n3519;
  wire [30:0] n3520;
  wire n3522;
  wire n3524;
  wire n3526;
  wire [2:0] n3527;
  reg [2:0] n3529;
  reg [3:0] n3533;
  reg [3:0] n3537;
  reg [2:0] n3541;
  reg n3545;
  wire [30:0] n3546;
  wire n3548;
  wire n3550;
  wire n3552;
  wire n3554;
  wire n3556;
  wire [4:0] n3557;
  reg [2:0] n3559;
  reg n3562;
  reg [3:0] n3566;
  reg [3:0] n3570;
  reg [2:0] n3574;
  reg n3577;
  reg n3580;
  reg n3584;
  wire [2:0] n3587;
  wire [2:0] n3588;
  wire n3590;
  wire [3:0] n3592;
  wire [3:0] n3594;
  wire [2:0] n3596;
  wire n3598;
  wire n3600;
  wire n3602;
  wire [2:0] n3604;
  wire [2:0] n3605;
  wire n3607;
  wire [3:0] n3608;
  wire [3:0] n3609;
  wire [2:0] n3610;
  wire n3612;
  wire n3614;
  wire n3615;
  wire n3617;
  wire n3619;
  wire n3621;
  wire n3623;
  wire [30:0] n3624;
  wire n3626;
  wire [1:0] n3628;
  wire [30:0] n3629;
  wire [1:0] n3630;
  wire n3633;
  wire n3635;
  wire n3636;
  wire n3638;
  wire n3639;
  reg n3641;
  reg [1:0] n3643;
  reg n3646;
  wire n3648;
  wire [1:0] n3650;
  wire [30:0] n3651;
  wire [1:0] n3652;
  wire n3654;
  wire n3656;
  wire n3657;
  wire n3659;
  wire n3660;
  reg n3663;
  reg [1:0] n3665;
  reg n3668;
  wire n3670;
  wire [2:0] n3671;
  reg [2:0] n3673;
  reg n3677;
  reg [2:0] n3679;
  reg n3681;
  reg [1:0] n3683;
  reg n3685;
  reg [3:0] n3688;
  reg n3692;
  reg n3696;
  reg [1:0] n3699;
  reg n3703;
  reg n3707;
  wire n3709;
  wire n3711;
  wire n3712;
  wire n3714;
  wire n3715;
  wire n3717;
  wire n3718;
  wire n3721;
  wire n3723;
  wire n3724;
  wire n3726;
  wire n3727;
  wire n3729;
  wire n3730;
  wire n3733;
  wire n3735;
  wire n3736;
  wire n3738;
  wire n3739;
  wire n3741;
  wire n3742;
  wire n3745;
  wire n3747;
  wire n3748;
  wire n3750;
  wire n3751;
  wire n3753;
  wire n3754;
  wire [30:0] n3755;
  wire n3757;
  wire n3759;
  wire [1:0] n3760;
  reg n3764;
  reg n3767;
  reg n3770;
  reg n3773;
  wire n3775;
  wire [30:0] n3777;
  wire n3779;
  wire [2:0] n3781;
  wire n3786;
  wire n3787;
  wire n3789;
  wire n3790;
  wire n3792;
  wire n3793;
  wire n3794;
  wire n3796;
  wire n3797;
  wire n3799;
  wire n3800;
  wire n3801;
  wire n3803;
  wire n3804;
  wire n3806;
  wire n3807;
  wire n3808;
  wire n3810;
  wire n3811;
  wire n3813;
  wire [7:0] n3814;
  reg n3816;
  wire n3819;
  wire n3821;
  wire [1:0] n3822;
  reg n3826;
  reg n3828;
  reg n3831;
  reg n3834;
  wire n3836;
  wire n3838;
  wire n3839;
  wire n3841;
  wire n3842;
  wire n3844;
  wire n3845;
  wire n3847;
  wire n3848;
  wire n3850;
  wire n3851;
  wire n3853;
  wire n3854;
  wire n3856;
  wire n3857;
  wire [30:0] n3858;
  wire n3860;
  wire n3862;
  wire [1:0] n3863;
  reg [2:0] n3865;
  reg n3868;
  reg n3871;
  reg n3874;
  reg n3877;
  wire n3879;
  wire [30:0] n3880;
  wire n3881;
  wire n3882;
  wire [2:0] n3885;
  wire n3888;
  wire n3890;
  wire n3892;
  wire [1:0] n3893;
  reg [2:0] n3895;
  reg [2:0] n3898;
  reg n3901;
  reg n3904;
  reg n3907;
  reg n3909;
  wire n3911;
  wire [30:0] n3912;
  wire n3913;
  wire [2:0] n3916;
  wire n3919;
  wire n3921;
  wire n3923;
  wire [1:0] n3924;
  reg [2:0] n3926;
  reg [2:0] n3929;
  reg n3932;
  reg n3935;
  reg n3938;
  reg n3940;
  wire n3942;
  wire [30:0] n3943;
  wire n3944;
  wire n3945;
  wire [2:0] n3948;
  wire n3951;
  wire n3953;
  wire n3955;
  wire [1:0] n3956;
  reg [2:0] n3958;
  reg [2:0] n3961;
  reg n3964;
  reg n3967;
  reg n3970;
  reg n3972;
  wire n3974;
  wire [30:0] n3975;
  wire n3976;
  wire [2:0] n3979;
  wire n3982;
  wire n3984;
  wire n3986;
  wire [1:0] n3987;
  reg [2:0] n3989;
  reg [2:0] n3992;
  reg n3995;
  reg n3998;
  reg n4001;
  reg n4003;
  wire n4005;
  wire n4007;
  wire [30:0] n4008;
  wire n4011;
  wire n4013;
  wire n4015;
  wire [2:0] n4016;
  reg [2:0] n4019;
  reg n4022;
  reg n4025;
  reg [2:0] n4027;
  reg [3:0] n4030;
  reg [3:0] n4032;
  reg n4035;
  reg n4038;
  reg n4042;
  reg n4045;
  reg n4048;
  wire n4050;
  wire [30:0] n4051;
  wire n4053;
  wire n4055;
  wire n4057;
  wire n4059;
  wire [3:0] n4060;
  reg [2:0] n4062;
  reg n4066;
  reg [3:0] n4070;
  reg [3:0] n4074;
  reg [2:0] n4078;
  reg n4081;
  reg n4084;
  reg n4087;
  reg n4091;
  wire n4093;
  wire [30:0] n4096;
  wire n4098;
  wire [2:0] n4100;
  wire n4105;
  wire n4106;
  wire n4108;
  wire n4109;
  wire n4111;
  wire n4112;
  wire n4113;
  wire n4115;
  wire n4116;
  wire n4118;
  wire n4119;
  wire n4120;
  wire n4122;
  wire n4123;
  wire n4125;
  wire n4126;
  wire n4127;
  wire n4129;
  wire n4130;
  wire n4132;
  wire [7:0] n4133;
  reg n4135;
  wire [2:0] n4138;
  wire [2:0] n4140;
  wire [3:0] n4143;
  wire [3:0] n4146;
  wire [2:0] n4149;
  wire n4151;
  wire n4153;
  wire n4155;
  wire [3:0] n4156;
  reg [2:0] n4158;
  reg [2:0] n4160;
  reg n4164;
  reg [3:0] n4167;
  reg [3:0] n4170;
  reg [2:0] n4173;
  reg n4176;
  reg n4179;
  reg n4182;
  reg n4186;
  wire n4188;
  wire n4190;
  wire n4191;
  wire n4193;
  wire n4194;
  wire n4196;
  wire n4197;
  wire n4199;
  wire n4200;
  wire n4202;
  wire n4203;
  wire n4205;
  wire n4206;
  wire n4208;
  wire n4209;
  wire [30:0] n4210;
  wire n4212;
  wire n4214;
  wire n4216;
  wire [2:0] n4217;
  reg [3:0] n4221;
  reg [2:0] n4225;
  reg n4228;
  reg n4231;
  wire n4233;
  wire [30:0] n4235;
  wire [2:0] n4237;
  wire n4242;
  wire n4243;
  wire n4245;
  wire n4246;
  wire n4248;
  wire n4249;
  wire n4250;
  wire n4252;
  wire n4253;
  wire n4255;
  wire n4256;
  wire n4257;
  wire n4259;
  wire n4260;
  wire n4262;
  wire n4263;
  wire n4264;
  wire n4266;
  wire n4267;
  wire n4269;
  wire [7:0] n4270;
  reg n4272;
  wire [2:0] n4275;
  wire [2:0] n4278;
  wire n4280;
  wire n4282;
  wire n4284;
  wire [2:0] n4285;
  reg [2:0] n4287;
  reg [2:0] n4290;
  reg [3:0] n4294;
  reg [2:0] n4297;
  reg n4300;
  reg n4303;
  wire n4305;
  wire n4307;
  wire n4308;
  wire n4310;
  wire n4311;
  wire n4313;
  wire n4314;
  wire n4316;
  wire n4317;
  wire n4319;
  wire n4320;
  wire n4322;
  wire n4323;
  wire n4325;
  wire n4326;
  wire [30:0] n4327;
  wire n4329;
  wire n4331;
  wire n4333;
  wire [2:0] n4334;
  reg [2:0] n4336;
  reg [3:0] n4340;
  reg [3:0] n4344;
  reg [2:0] n4348;
  reg n4351;
  reg n4355;
  wire n4357;
  wire n4359;
  wire n4360;
  wire n4362;
  wire n4363;
  wire n4365;
  wire n4366;
  wire n4368;
  wire n4369;
  wire n4371;
  wire n4372;
  wire n4374;
  wire n4375;
  wire n4377;
  wire n4378;
  wire [30:0] n4379;
  wire n4381;
  wire n4383;
  wire [1:0] n4384;
  reg n4387;
  reg n4390;
  reg [2:0] n4393;
  reg n4396;
  wire n4398;
  wire [30:0] n4399;
  wire n4401;
  wire n4403;
  wire [1:0] n4404;
  reg n4407;
  reg [3:0] n4410;
  reg [2:0] n4413;
  reg n4416;
  reg n4419;
  wire n4421;
  wire n4423;
  wire n4425;
  wire n4427;
  wire n4429;
  wire n4430;
  wire [58:0] n4431;
  reg [2:0] n4464;
  reg [2:0] n4469;
  reg [1:0] n4475;
  reg n4478;
  reg n4481;
  wire [1:0] n4482;
  wire [1:0] n4483;
  wire [1:0] n4484;
  wire [1:0] n4485;
  wire [1:0] n4486;
  wire [1:0] n4487;
  wire [1:0] n4488;
  wire [1:0] n4489;
  wire [1:0] n4490;
  reg [1:0] n4493;
  wire [1:0] n4494;
  wire [1:0] n4495;
  wire [1:0] n4496;
  wire [1:0] n4497;
  wire [1:0] n4498;
  wire [1:0] n4499;
  wire [1:0] n4500;
  wire [1:0] n4501;
  wire [1:0] n4502;
  reg [1:0] n4505;
  reg n4514;
  reg n4517;
  reg [2:0] n4520;
  reg n4523;
  wire n4524;
  wire n4525;
  wire n4526;
  wire n4527;
  wire n4528;
  wire n4529;
  wire n4530;
  wire n4531;
  wire n4532;
  wire n4533;
  wire n4534;
  wire n4535;
  wire n4537;
  wire n4539;
  wire n4540;
  wire n4541;
  wire n4542;
  wire n4543;
  wire n4544;
  wire n4545;
  reg n4548;
  wire [1:0] n4549;
  wire [1:0] n4550;
  wire [1:0] n4551;
  wire [1:0] n4552;
  wire [1:0] n4553;
  wire [1:0] n4554;
  wire [1:0] n4555;
  wire [1:0] n4556;
  wire [1:0] n4557;
  wire [1:0] n4558;
  wire [1:0] n4559;
  wire [1:0] n4560;
  wire [1:0] n4562;
  wire [1:0] n4564;
  wire [1:0] n4565;
  wire [1:0] n4566;
  wire [1:0] n4567;
  wire [1:0] n4568;
  wire [1:0] n4569;
  wire [1:0] n4570;
  reg [1:0] n4573;
  wire n4574;
  wire n4575;
  wire n4576;
  wire n4577;
  wire n4578;
  wire n4579;
  wire n4581;
  wire n4583;
  wire n4584;
  wire n4585;
  wire n4586;
  wire n4587;
  wire n4588;
  wire n4589;
  reg n4592;
  reg [3:0] n4598;
  reg n4606;
  reg n4610;
  reg n4615;
  reg n4618;
  reg [2:0] n4621;
  reg n4624;
  reg n4627;
  reg n4630;
  reg n4634;
  reg n4637;
  reg n4640;
  reg n4643;
  reg n4646;
  reg n4650;
  reg n4654;
  reg n4658;
  reg n4662;
  reg n4666;
  reg n4669;
  reg n4672;
  reg n4676;
  reg n4680;
  reg n4684;
  reg [1:0] n4687;
  reg n4691;
  reg n4695;
  reg n4699;
  reg n4702;
  reg n4705;
  reg n4708;
  wire n4710;
  wire [2:0] n4711;
  wire [2:0] n4712;
  wire n4714;
  wire n4716;
  wire n4719;
  wire [3:0] n4721;
  wire n4724;
  wire [30:0] n4725;
  wire n4727;
  wire n4729;
  wire n4730;
  wire n4732;
  wire n4734;
  wire [2:0] n4735;
  reg [2:0] n4737;
  reg n4740;
  reg [3:0] n4742;
  reg n4745;
  reg [2:0] n4749;
  reg n4752;
  wire [2:0] n4755;
  wire [2:0] n4756;
  wire n4757;
  wire [3:0] n4758;
  wire n4759;
  wire [2:0] n4761;
  wire n4763;
  wire n4766;
  wire n4768;
  wire n4770;
  wire n4771;
  wire n4773;
  wire n4774;
  wire n4776;
  wire n4777;
  wire n4779;
  wire n4780;
  wire n4782;
  wire n4783;
  wire n4785;
  wire n4786;
  wire n4788;
  wire n4789;
  wire n4791;
  wire n4792;
  wire n4794;
  wire n4795;
  wire n4797;
  wire n4798;
  wire n4800;
  wire n4801;
  wire n4803;
  wire n4804;
  wire n4806;
  wire n4807;
  wire n4809;
  wire n4810;
  wire n4812;
  wire n4813;
  wire n4815;
  wire n4816;
  wire n4818;
  wire n4819;
  wire n4821;
  wire n4822;
  wire n4824;
  wire n4825;
  wire n4827;
  wire n4828;
  wire n4830;
  wire n4831;
  wire n4833;
  wire n4834;
  wire n4836;
  wire n4837;
  wire n4839;
  wire n4840;
  wire n4842;
  wire n4843;
  wire n4845;
  wire n4846;
  wire n4848;
  wire n4849;
  wire n4851;
  wire n4852;
  wire n4854;
  wire n4855;
  wire n4857;
  wire n4858;
  wire n4860;
  wire n4861;
  wire n4863;
  wire n4864;
  wire n4866;
  wire n4867;
  wire n4869;
  wire n4870;
  wire n4872;
  wire n4873;
  wire n4875;
  wire n4876;
  wire n4878;
  wire n4879;
  wire n4881;
  wire n4882;
  wire n4884;
  wire n4885;
  wire n4887;
  wire n4888;
  wire n4890;
  wire n4891;
  wire n4893;
  wire n4894;
  wire n4896;
  wire n4897;
  wire n4899;
  wire n4900;
  wire n4902;
  wire n4903;
  wire n4905;
  wire n4906;
  wire n4908;
  wire n4909;
  wire n4911;
  wire n4912;
  wire n4914;
  wire n4915;
  wire n4917;
  wire n4918;
  wire n4920;
  wire n4921;
  wire n4923;
  wire n4924;
  wire n4926;
  wire n4927;
  wire n4929;
  wire n4930;
  wire n4932;
  wire n4933;
  wire [30:0] n4934;
  wire n4936;
  wire n4938;
  wire n4939;
  wire n4941;
  wire n4943;
  wire [2:0] n4944;
  reg [2:0] n4946;
  reg n4949;
  reg [3:0] n4951;
  reg n4954;
  reg [2:0] n4958;
  reg n4961;
  wire n4963;
  wire n4965;
  wire n4966;
  wire n4968;
  wire n4969;
  wire n4971;
  wire n4972;
  wire n4974;
  wire n4975;
  wire n4977;
  wire n4978;
  wire n4980;
  wire n4981;
  wire n4983;
  wire n4984;
  wire n4986;
  wire n4988;
  wire [2:0] n4989;
  wire [2:0] n4990;
  wire [3:0] n4992;
  wire [30:0] n4993;
  wire n4995;
  wire n4997;
  wire n4998;
  wire n5000;
  wire [1:0] n5001;
  reg [2:0] n5003;
  reg [3:0] n5005;
  reg [2:0] n5008;
  wire [2:0] n5011;
  wire [2:0] n5012;
  wire n5013;
  wire [3:0] n5014;
  wire [2:0] n5016;
  wire n5019;
  wire n5021;
  wire n5023;
  wire n5024;
  wire n5026;
  wire n5027;
  wire n5029;
  wire n5030;
  wire n5032;
  wire n5033;
  wire n5035;
  wire n5036;
  wire n5038;
  wire n5039;
  wire n5041;
  wire n5042;
  wire n5044;
  wire n5045;
  wire n5047;
  wire n5048;
  wire n5050;
  wire n5051;
  wire n5053;
  wire n5054;
  wire n5056;
  wire n5057;
  wire n5059;
  wire n5060;
  wire n5062;
  wire n5063;
  wire n5065;
  wire n5066;
  wire n5068;
  wire n5069;
  wire n5071;
  wire n5072;
  wire n5074;
  wire n5075;
  wire n5077;
  wire n5078;
  wire n5080;
  wire n5081;
  wire n5083;
  wire n5084;
  wire n5086;
  wire n5087;
  wire n5089;
  wire n5090;
  wire n5092;
  wire n5093;
  wire n5095;
  wire n5096;
  wire n5098;
  wire n5099;
  wire n5101;
  wire n5102;
  wire n5104;
  wire n5105;
  wire n5107;
  wire n5108;
  wire n5110;
  wire n5111;
  wire n5113;
  wire n5114;
  wire n5116;
  wire n5117;
  wire n5119;
  wire n5120;
  wire n5122;
  wire n5123;
  wire n5125;
  wire n5126;
  wire n5128;
  wire n5129;
  wire n5131;
  wire n5132;
  wire n5134;
  wire n5135;
  wire n5137;
  wire n5138;
  wire n5140;
  wire n5141;
  wire n5143;
  wire n5144;
  wire n5146;
  wire n5147;
  wire n5149;
  wire n5150;
  wire n5152;
  wire n5153;
  wire n5155;
  wire n5156;
  wire n5158;
  wire n5159;
  wire n5161;
  wire n5162;
  wire n5164;
  wire n5165;
  wire n5167;
  wire n5168;
  wire n5170;
  wire n5171;
  wire n5173;
  wire n5174;
  wire n5176;
  wire n5177;
  wire n5179;
  wire n5180;
  wire n5182;
  wire n5183;
  wire n5185;
  wire n5186;
  wire [30:0] n5187;
  wire n5189;
  wire n5191;
  wire n5192;
  wire n5194;
  wire [1:0] n5195;
  reg [2:0] n5197;
  reg [3:0] n5199;
  reg [2:0] n5202;
  wire n5204;
  wire n5206;
  wire n5207;
  wire n5209;
  wire n5210;
  wire n5212;
  wire n5213;
  wire n5215;
  wire n5216;
  wire n5218;
  wire n5219;
  wire n5221;
  wire n5222;
  wire n5224;
  wire n5225;
  wire n5227;
  wire n5229;
  wire n5232;
  wire [3:0] n5234;
  wire n5237;
  wire [30:0] n5238;
  wire n5240;
  wire n5242;
  wire n5243;
  wire n5245;
  wire n5247;
  wire [2:0] n5248;
  reg [2:0] n5250;
  reg n5253;
  reg [3:0] n5255;
  reg n5258;
  reg [2:0] n5262;
  reg n5265;
  wire [2:0] n5268;
  wire [2:0] n5269;
  wire n5270;
  wire [3:0] n5271;
  wire n5272;
  wire [2:0] n5274;
  wire n5276;
  wire n5279;
  wire n5281;
  wire n5283;
  wire n5284;
  wire n5286;
  wire n5287;
  wire n5289;
  wire n5290;
  wire n5292;
  wire n5293;
  wire n5295;
  wire n5296;
  wire n5298;
  wire n5299;
  wire n5301;
  wire n5302;
  wire n5304;
  wire n5305;
  wire n5307;
  wire n5308;
  wire n5310;
  wire n5311;
  wire n5313;
  wire n5314;
  wire n5316;
  wire n5317;
  wire n5319;
  wire n5320;
  wire n5322;
  wire n5323;
  wire n5325;
  wire n5326;
  wire n5328;
  wire n5329;
  wire n5331;
  wire n5332;
  wire n5334;
  wire n5335;
  wire n5337;
  wire n5338;
  wire n5340;
  wire n5341;
  wire n5343;
  wire n5344;
  wire n5346;
  wire n5347;
  wire n5349;
  wire n5350;
  wire n5352;
  wire n5353;
  wire n5355;
  wire n5356;
  wire n5358;
  wire n5359;
  wire n5361;
  wire n5362;
  wire n5364;
  wire n5365;
  wire n5367;
  wire n5368;
  wire n5370;
  wire n5371;
  wire n5373;
  wire n5374;
  wire n5376;
  wire n5377;
  wire n5379;
  wire n5380;
  wire n5382;
  wire n5383;
  wire n5385;
  wire n5386;
  wire n5388;
  wire n5389;
  wire n5391;
  wire n5392;
  wire n5394;
  wire n5395;
  wire n5397;
  wire n5398;
  wire n5400;
  wire n5401;
  wire n5403;
  wire n5404;
  wire n5406;
  wire n5407;
  wire n5409;
  wire n5410;
  wire n5412;
  wire n5413;
  wire n5415;
  wire n5416;
  wire n5418;
  wire n5419;
  wire n5421;
  wire n5422;
  wire n5424;
  wire n5425;
  wire n5427;
  wire n5428;
  wire n5430;
  wire n5431;
  wire n5433;
  wire n5434;
  wire n5436;
  wire n5437;
  wire n5439;
  wire n5440;
  wire n5442;
  wire n5443;
  wire n5445;
  wire n5446;
  wire [30:0] n5447;
  wire n5449;
  wire n5451;
  wire n5452;
  wire n5454;
  wire n5456;
  wire [2:0] n5457;
  reg [2:0] n5459;
  reg n5462;
  reg [3:0] n5464;
  reg n5467;
  reg [2:0] n5471;
  reg n5474;
  wire n5476;
  wire n5478;
  wire n5479;
  wire n5481;
  wire n5482;
  wire n5484;
  wire n5485;
  wire n5487;
  wire n5488;
  wire n5490;
  wire n5491;
  wire n5493;
  wire n5494;
  wire n5496;
  wire n5497;
  wire n5499;
  wire n5501;
  wire n5504;
  wire [3:0] n5506;
  wire n5509;
  wire [30:0] n5510;
  wire n5512;
  wire n5514;
  wire n5515;
  wire n5517;
  wire n5519;
  wire [2:0] n5520;
  reg [2:0] n5522;
  reg n5525;
  reg [3:0] n5527;
  reg n5530;
  reg [2:0] n5534;
  reg n5537;
  wire [2:0] n5540;
  wire [2:0] n5541;
  wire n5542;
  wire [3:0] n5543;
  wire n5544;
  wire [2:0] n5546;
  wire n5548;
  wire n5551;
  wire n5553;
  wire n5555;
  wire n5556;
  wire n5558;
  wire n5559;
  wire n5561;
  wire n5562;
  wire n5564;
  wire n5565;
  wire n5567;
  wire n5568;
  wire n5570;
  wire n5571;
  wire n5573;
  wire n5574;
  wire n5576;
  wire n5577;
  wire n5579;
  wire n5580;
  wire n5582;
  wire n5583;
  wire n5585;
  wire n5586;
  wire n5588;
  wire n5589;
  wire n5591;
  wire n5592;
  wire n5594;
  wire n5595;
  wire n5597;
  wire n5598;
  wire n5600;
  wire n5601;
  wire n5603;
  wire n5604;
  wire n5606;
  wire n5607;
  wire n5609;
  wire n5610;
  wire n5612;
  wire n5613;
  wire n5615;
  wire n5616;
  wire n5618;
  wire n5619;
  wire n5621;
  wire n5622;
  wire n5624;
  wire n5625;
  wire n5627;
  wire n5628;
  wire n5630;
  wire n5631;
  wire n5633;
  wire n5634;
  wire n5636;
  wire n5637;
  wire n5639;
  wire n5640;
  wire n5642;
  wire n5643;
  wire n5645;
  wire n5646;
  wire n5648;
  wire n5649;
  wire n5651;
  wire n5652;
  wire n5654;
  wire n5655;
  wire n5657;
  wire n5658;
  wire n5660;
  wire n5661;
  wire n5663;
  wire n5664;
  wire n5666;
  wire n5667;
  wire n5669;
  wire n5670;
  wire n5672;
  wire n5673;
  wire n5675;
  wire n5676;
  wire n5678;
  wire n5679;
  wire n5681;
  wire n5682;
  wire n5684;
  wire n5685;
  wire n5687;
  wire n5688;
  wire n5690;
  wire n5691;
  wire n5693;
  wire n5694;
  wire n5696;
  wire n5697;
  wire n5699;
  wire n5700;
  wire n5702;
  wire n5703;
  wire n5705;
  wire n5706;
  wire n5708;
  wire n5709;
  wire n5711;
  wire n5712;
  wire n5714;
  wire n5715;
  wire n5717;
  wire n5718;
  wire [30:0] n5719;
  wire n5721;
  wire n5723;
  wire n5724;
  wire n5726;
  wire n5728;
  wire [2:0] n5729;
  reg [2:0] n5731;
  reg n5734;
  reg [3:0] n5736;
  reg n5739;
  reg [2:0] n5743;
  reg n5746;
  wire n5748;
  wire n5750;
  wire n5751;
  wire n5753;
  wire n5754;
  wire n5756;
  wire n5757;
  wire n5759;
  wire n5760;
  wire n5762;
  wire n5763;
  wire n5765;
  wire n5766;
  wire n5768;
  wire n5769;
  wire [7:0] n5770;
  reg [2:0] n5776;
  reg [2:0] n5778;
  reg n5781;
  reg [2:0] n5783;
  reg [3:0] n5785;
  reg n5788;
  reg [2:0] n5790;
  reg n5793;
  reg n5796;
  wire n5798;
  wire n5800;
  wire n5802;
  wire n5803;
  wire n5805;
  wire n5806;
  wire n5808;
  wire n5809;
  wire n5811;
  wire n5812;
  wire n5814;
  wire n5815;
  wire n5817;
  wire n5818;
  wire n5820;
  wire n5821;
  wire n5823;
  wire n5824;
  wire n5826;
  wire n5827;
  wire n5829;
  wire n5830;
  wire n5832;
  wire n5833;
  wire n5835;
  wire n5836;
  wire n5838;
  wire n5839;
  wire n5841;
  wire n5842;
  wire n5844;
  wire n5845;
  wire n5847;
  wire n5848;
  wire n5850;
  wire n5851;
  wire n5853;
  wire n5854;
  wire n5856;
  wire n5857;
  wire n5859;
  wire n5860;
  wire n5862;
  wire n5863;
  wire n5865;
  wire n5866;
  wire n5868;
  wire n5869;
  wire n5871;
  wire n5872;
  wire n5874;
  wire n5875;
  wire n5877;
  wire n5878;
  wire n5880;
  wire n5881;
  wire n5883;
  wire n5884;
  wire n5886;
  wire n5887;
  wire n5889;
  wire n5890;
  wire n5892;
  wire n5893;
  wire n5895;
  wire n5896;
  wire n5898;
  wire n5899;
  wire n5901;
  wire n5902;
  wire n5904;
  wire n5905;
  wire n5907;
  wire n5908;
  wire n5910;
  wire n5911;
  wire n5913;
  wire n5914;
  wire n5916;
  wire n5917;
  wire n5919;
  wire n5920;
  wire n5922;
  wire n5923;
  wire n5925;
  wire n5926;
  wire n5928;
  wire n5929;
  wire n5931;
  wire n5932;
  wire n5934;
  wire n5935;
  wire n5937;
  wire n5938;
  wire n5940;
  wire n5941;
  wire n5943;
  wire n5944;
  wire n5946;
  wire n5947;
  wire n5949;
  wire n5950;
  wire n5952;
  wire n5953;
  wire n5955;
  wire n5956;
  wire n5958;
  wire n5959;
  wire n5961;
  wire n5962;
  wire n5964;
  wire n5965;
  wire n5967;
  wire n5968;
  wire n5970;
  wire n5971;
  wire n5973;
  wire n5974;
  wire n5976;
  wire n5977;
  wire n5979;
  wire n5980;
  wire n5982;
  wire n5983;
  wire n5985;
  wire n5986;
  wire n5988;
  wire n5989;
  wire n5991;
  wire n5992;
  wire n5994;
  wire n5995;
  wire n5997;
  wire n5998;
  wire n6000;
  wire n6001;
  wire n6003;
  wire n6004;
  wire n6006;
  wire n6007;
  wire n6009;
  wire n6010;
  wire n6012;
  wire n6013;
  wire n6015;
  wire n6016;
  wire n6018;
  wire n6019;
  wire n6021;
  wire n6022;
  wire n6024;
  wire n6025;
  wire n6027;
  wire n6028;
  wire n6030;
  wire n6031;
  wire n6033;
  wire n6034;
  wire n6036;
  wire n6037;
  wire n6039;
  wire n6040;
  wire n6042;
  wire n6043;
  wire n6045;
  wire n6046;
  wire n6048;
  wire n6049;
  wire n6051;
  wire n6052;
  wire n6054;
  wire n6055;
  wire n6057;
  wire n6058;
  wire n6060;
  wire n6061;
  wire n6063;
  wire n6064;
  wire n6066;
  wire n6067;
  wire n6069;
  wire n6070;
  wire n6072;
  wire n6073;
  wire n6075;
  wire n6076;
  wire n6078;
  wire n6079;
  wire n6081;
  wire n6082;
  wire n6084;
  wire n6085;
  wire n6087;
  wire n6088;
  wire n6090;
  wire n6091;
  wire n6093;
  wire n6094;
  wire n6096;
  wire n6097;
  wire n6099;
  wire n6100;
  wire n6102;
  wire n6103;
  wire n6105;
  wire n6106;
  wire n6108;
  wire n6109;
  wire n6111;
  wire n6112;
  wire n6114;
  wire n6115;
  wire n6117;
  wire n6118;
  wire n6120;
  wire n6121;
  wire n6123;
  wire n6124;
  wire n6126;
  wire n6127;
  wire n6129;
  wire n6130;
  wire n6132;
  wire n6133;
  wire n6135;
  wire n6136;
  wire n6138;
  wire n6139;
  wire n6141;
  wire n6142;
  wire n6144;
  wire n6145;
  wire n6147;
  wire n6148;
  wire n6150;
  wire n6151;
  wire n6153;
  wire n6154;
  wire n6156;
  wire n6157;
  wire n6159;
  wire n6160;
  wire n6162;
  wire n6163;
  wire n6165;
  wire n6166;
  wire n6168;
  wire n6169;
  wire n6171;
  wire n6172;
  wire n6174;
  wire n6175;
  wire n6177;
  wire n6178;
  wire n6180;
  wire n6181;
  wire n6183;
  wire n6184;
  wire n6186;
  wire n6187;
  wire n6189;
  wire n6190;
  wire n6192;
  wire n6193;
  wire n6195;
  wire n6196;
  wire n6198;
  wire n6199;
  wire n6201;
  wire n6202;
  wire n6204;
  wire n6205;
  wire n6207;
  wire n6208;
  wire n6210;
  wire n6211;
  wire n6213;
  wire n6214;
  wire n6216;
  wire n6217;
  wire n6219;
  wire n6220;
  wire n6222;
  wire n6223;
  wire n6225;
  wire n6226;
  wire n6228;
  wire n6229;
  wire n6231;
  wire n6232;
  wire n6234;
  wire n6235;
  wire n6237;
  wire n6238;
  wire n6240;
  wire n6241;
  wire n6243;
  wire n6244;
  wire n6246;
  wire n6247;
  wire n6249;
  wire n6250;
  wire n6252;
  wire n6253;
  wire n6255;
  wire n6256;
  wire n6258;
  wire n6259;
  wire n6261;
  wire n6262;
  wire n6264;
  wire n6265;
  wire n6267;
  wire n6268;
  wire n6270;
  wire n6271;
  wire n6273;
  wire n6274;
  wire n6276;
  wire n6277;
  wire n6279;
  wire n6280;
  wire n6282;
  wire n6283;
  wire n6285;
  wire n6286;
  wire n6288;
  wire n6289;
  wire n6291;
  wire n6292;
  wire n6294;
  wire n6295;
  wire n6297;
  wire n6298;
  wire n6300;
  wire n6301;
  wire n6303;
  wire n6304;
  wire n6306;
  wire n6307;
  wire n6309;
  wire n6311;
  wire n6312;
  wire n6314;
  wire n6316;
  wire n6318;
  wire n6320;
  wire [30:0] n6321;
  wire n6323;
  wire n6325;
  wire [1:0] n6326;
  wire n6328;
  wire [1:0] n6329;
  wire [2:0] n6331;
  wire [2:0] n6333;
  wire n6336;
  wire n6338;
  wire [1:0] n6339;
  wire n6341;
  wire [1:0] n6342;
  wire [2:0] n6344;
  wire [2:0] n6346;
  wire n6349;
  wire n6351;
  wire [3:0] n6352;
  reg n6356;
  reg n6359;
  reg n6363;
  reg [2:0] n6365;
  reg n6367;
  reg [2:0] n6371;
  reg n6374;
  reg n6377;
  wire n6379;
  wire n6381;
  wire n6382;
  wire n6384;
  wire n6385;
  wire n6387;
  wire n6388;
  wire [30:0] n6389;
  wire n6391;
  wire [1:0] n6392;
  wire n6394;
  wire [1:0] n6395;
  wire [3:0] n6398;
  wire [3:0] n6400;
  wire n6402;
  wire [1:0] n6403;
  wire n6405;
  wire [1:0] n6406;
  wire [3:0] n6409;
  wire [3:0] n6411;
  wire n6413;
  wire n6415;
  wire [3:0] n6416;
  reg n6420;
  reg n6423;
  reg [3:0] n6425;
  reg [2:0] n6429;
  reg n6432;
  reg n6435;
  reg n6439;
  wire n6441;
  wire n6443;
  wire n6444;
  wire n6446;
  wire n6447;
  wire n6449;
  wire n6450;
  wire [30:0] n6451;
  wire n6453;
  wire n6455;
  wire n6456;
  wire [3:0] n6459;
  wire n6461;
  wire n6462;
  wire n6463;
  wire [3:0] n6466;
  wire n6468;
  wire n6470;
  wire [3:0] n6471;
  reg [2:0] n6474;
  reg [3:0] n6477;
  reg [2:0] n6479;
  reg [3:0] n6482;
  reg [3:0] n6484;
  reg [2:0] n6488;
  reg n6491;
  reg n6494;
  reg n6497;
  reg n6500;
  wire n6502;
  wire n6504;
  wire n6505;
  wire n6507;
  wire n6508;
  wire n6510;
  wire n6511;
  wire [30:0] n6512;
  wire n6514;
  wire n6516;
  wire n6517;
  wire [3:0] n6520;
  wire n6522;
  wire n6524;
  wire n6526;
  wire [3:0] n6527;
  reg [2:0] n6530;
  reg [3:0] n6533;
  reg [2:0] n6535;
  reg [3:0] n6538;
  reg [3:0] n6540;
  reg n6543;
  reg n6546;
  reg [2:0] n6549;
  reg n6552;
  reg n6556;
  reg n6560;
  wire n6562;
  wire n6564;
  wire n6565;
  wire n6567;
  wire n6568;
  wire n6570;
  wire n6571;
  wire n6573;
  wire n6575;
  wire n6576;
  wire n6578;
  wire n6579;
  wire n6581;
  wire n6582;
  wire n6584;
  wire n6585;
  wire n6587;
  wire n6588;
  wire n6590;
  wire n6591;
  wire n6593;
  wire n6594;
  wire n6596;
  wire n6598;
  wire n6599;
  wire n6601;
  wire n6602;
  wire n6604;
  wire n6605;
  wire n6607;
  wire n6609;
  wire n6610;
  wire n6612;
  wire n6614;
  wire n6615;
  wire [30:0] n6616;
  wire n6618;
  wire [1:0] n6620;
  wire [30:0] n6621;
  wire [1:0] n6622;
  wire n6625;
  wire n6627;
  wire n6628;
  wire n6630;
  wire n6631;
  reg n6633;
  reg [1:0] n6635;
  reg n6638;
  wire n6640;
  wire [1:0] n6642;
  wire [30:0] n6643;
  wire [1:0] n6644;
  wire n6647;
  wire n6649;
  wire n6650;
  wire n6652;
  wire n6653;
  reg n6655;
  reg [1:0] n6657;
  reg n6660;
  wire n6662;
  wire [2:0] n6663;
  reg [2:0] n6665;
  reg n6669;
  reg [2:0] n6671;
  reg n6673;
  reg [1:0] n6675;
  reg n6677;
  reg [3:0] n6680;
  reg n6684;
  reg [1:0] n6687;
  reg n6691;
  reg n6695;
  wire n6697;
  wire n6699;
  wire n6700;
  wire n6702;
  wire n6703;
  wire n6705;
  wire n6706;
  wire [30:0] n6707;
  wire n6709;
  wire [1:0] n6711;
  wire [30:0] n6712;
  wire [1:0] n6713;
  wire n6716;
  wire n6718;
  wire n6719;
  wire n6721;
  wire n6722;
  reg n6724;
  reg [1:0] n6726;
  reg n6729;
  wire n6731;
  wire [1:0] n6733;
  wire [30:0] n6734;
  wire [1:0] n6735;
  wire n6737;
  wire n6739;
  wire n6740;
  wire n6742;
  wire n6743;
  reg n6746;
  reg [1:0] n6748;
  reg n6751;
  wire n6753;
  wire [2:0] n6754;
  reg [2:0] n6756;
  reg n6760;
  reg [2:0] n6762;
  reg n6764;
  reg [1:0] n6766;
  reg n6768;
  reg [3:0] n6771;
  reg n6775;
  reg [1:0] n6778;
  reg n6782;
  reg n6786;
  wire n6788;
  wire n6790;
  wire n6791;
  wire n6793;
  wire n6794;
  wire n6796;
  wire n6797;
  wire [30:0] n6798;
  wire n6800;
  wire n6804;
  wire n6806;
  wire n6808;
  wire [3:0] n6809;
  reg [2:0] n6811;
  reg n6814;
  reg [2:0] n6816;
  reg [2:0] n6818;
  reg [3:0] n6820;
  reg n6823;
  reg [2:0] n6827;
  reg n6830;
  reg n6833;
  reg n6836;
  reg n6839;
  wire n6841;
  wire [30:0] n6842;
  wire n6844;
  wire n6848;
  wire n6850;
  wire n6852;
  wire [3:0] n6853;
  reg [2:0] n6855;
  reg n6858;
  reg [2:0] n6860;
  reg [2:0] n6862;
  reg [3:0] n6864;
  reg n6867;
  reg [2:0] n6871;
  reg n6874;
  reg n6877;
  reg n6880;
  reg n6883;
  wire n6885;
  wire [30:0] n6886;
  wire n6888;
  wire n6890;
  wire n6892;
  wire [2:0] n6893;
  reg [3:0] n6897;
  reg [2:0] n6901;
  reg n6904;
  reg n6907;
  reg n6910;
  reg n6913;
  wire n6915;
  wire n6917;
  wire n6918;
  wire n6920;
  wire n6921;
  wire n6923;
  wire n6924;
  wire n6926;
  wire n6927;
  wire n6929;
  wire n6930;
  wire n6932;
  wire n6933;
  wire n6935;
  wire n6936;
  wire [30:0] n6937;
  wire n6939;
  wire [2:0] n6940;
  wire n6942;
  wire [2:0] n6943;
  wire n6946;
  wire [2:0] n6948;
  wire n6950;
  wire [1:0] n6951;
  reg n6953;
  reg [2:0] n6955;
  reg [2:0] n6958;
  reg n6961;
  reg n6964;
  reg [1:0] n6967;
  wire n6969;
  wire n6971;
  wire n6972;
  wire n6974;
  wire n6975;
  wire n6977;
  wire n6978;
  wire n6980;
  wire n6981;
  wire n6983;
  wire n6984;
  wire n6986;
  wire n6987;
  wire n6989;
  wire n6990;
  wire [30:0] n6991;
  wire [2:0] n6992;
  wire [2:0] n6993;
  wire n6995;
  wire n6998;
  wire n7000;
  wire n7002;
  wire [1:0] n7003;
  reg [2:0] n7005;
  reg n7007;
  reg [2:0] n7010;
  reg n7013;
  reg [1:0] n7016;
  reg n7019;
  wire n7021;
  wire n7023;
  wire n7024;
  wire n7026;
  wire n7027;
  wire n7029;
  wire n7030;
  wire n7032;
  wire n7033;
  wire n7035;
  wire n7036;
  wire n7038;
  wire n7039;
  wire n7041;
  wire n7042;
  wire [30:0] n7043;
  wire n7044;
  wire n7046;
  wire n7048;
  wire n7049;
  wire n7050;
  wire [3:0] n7053;
  wire n7055;
  wire n7057;
  wire [3:0] n7058;
  reg [2:0] n7061;
  wire [2:0] n7062;
  reg [2:0] n7064;
  wire n7065;
  reg n7067;
  reg n7070;
  reg [3:0] n7073;
  reg [3:0] n7077;
  reg [3:0] n7079;
  reg n7082;
  reg [2:0] n7086;
  reg n7089;
  reg n7092;
  reg [1:0] n7095;
  reg n7098;
  reg n7101;
  wire n7103;
  wire n7105;
  wire n7106;
  wire n7108;
  wire n7109;
  wire n7111;
  wire n7112;
  wire [30:0] n7113;
  wire n7115;
  wire n7116;
  wire n7118;
  wire n7119;
  wire n7120;
  wire [3:0] n7123;
  wire n7125;
  wire n7127;
  wire [3:0] n7128;
  reg [2:0] n7131;
  wire [2:0] n7132;
  reg [2:0] n7134;
  wire n7135;
  reg n7137;
  reg n7140;
  reg [3:0] n7143;
  reg [3:0] n7147;
  reg [3:0] n7149;
  reg n7152;
  reg [2:0] n7156;
  reg n7159;
  reg n7162;
  reg [1:0] n7165;
  reg n7168;
  reg n7171;
  wire n7173;
  wire n7175;
  wire n7176;
  wire n7178;
  wire n7179;
  wire n7181;
  wire n7182;
  wire [30:0] n7183;
  wire [2:0] n7184;
  wire n7187;
  wire n7190;
  wire [1:0] n7191;
  reg [2:0] n7193;
  reg [2:0] n7195;
  reg n7197;
  reg n7200;
  reg n7203;
  reg n7207;
  wire [2:0] n7210;
  wire [2:0] n7212;
  wire [3:0] n7213;
  wire [3:0] n7215;
  wire n7217;
  wire n7219;
  wire n7221;
  wire n7223;
  wire n7225;
  wire n7226;
  wire n7228;
  wire n7229;
  wire n7231;
  wire n7232;
  wire [30:0] n7233;
  wire n7235;
  wire [3:0] n7238;
  wire [3:0] n7240;
  wire n7243;
  wire n7246;
  wire [1:0] n7247;
  reg [2:0] n7249;
  reg [2:0] n7251;
  reg [3:0] n7253;
  reg n7256;
  reg n7260;
  wire [2:0] n7263;
  wire [2:0] n7264;
  wire [2:0] n7266;
  wire [3:0] n7268;
  wire n7270;
  wire n7272;
  wire n7274;
  wire n7276;
  wire n7277;
  wire [24:0] n7278;
  reg [2:0] n7294;
  reg [2:0] n7300;
  reg n7303;
  reg n7306;
  wire [2:0] n7307;
  wire [2:0] n7308;
  wire [2:0] n7309;
  reg [2:0] n7312;
  wire n7313;
  wire n7314;
  wire n7315;
  reg n7318;
  reg n7321;
  reg n7325;
  wire [2:0] n7327;
  wire [2:0] n7328;
  reg [2:0] n7331;
  wire n7333;
  wire n7334;
  reg n7337;
  wire n7338;
  wire n7339;
  wire n7340;
  wire n7342;
  wire n7343;
  wire n7344;
  wire n7345;
  wire n7346;
  wire n7347;
  wire n7348;
  reg n7351;
  wire [1:0] n7352;
  wire [1:0] n7353;
  wire [1:0] n7354;
  wire [1:0] n7356;
  wire [1:0] n7357;
  wire [1:0] n7358;
  wire [1:0] n7359;
  wire [1:0] n7360;
  wire [1:0] n7361;
  wire [1:0] n7362;
  reg [1:0] n7365;
  wire n7366;
  wire n7367;
  wire n7368;
  wire n7370;
  wire n7371;
  wire n7372;
  wire n7373;
  reg n7376;
  reg [3:0] n7379;
  reg n7383;
  reg n7386;
  reg [2:0] n7389;
  reg n7392;
  reg n7395;
  reg n7398;
  reg n7401;
  reg [2:0] n7408;
  reg n7411;
  reg n7414;
  reg n7417;
  reg n7420;
  reg n7423;
  reg n7426;
  reg n7429;
  reg n7432;
  reg n7435;
  reg [1:0] n7438;
  reg [1:0] n7444;
  reg n7447;
  reg n7450;
  reg n7453;
  wire [1:0] n7454;
  reg [2:0] n7455;
  reg [2:0] n7457;
  reg [1:0] n7459;
  reg n7462;
  reg n7465;
  wire [1:0] n7467;
  reg [1:0] n7469;
  wire n7470;
  wire n7471;
  reg n7473;
  wire n7474;
  reg n7476;
  reg n7480;
  reg n7483;
  reg [2:0] n7485;
  reg n7487;
  wire n7490;
  reg n7491;
  wire [1:0] n7492;
  reg [1:0] n7493;
  reg n7495;
  reg [3:0] n7499;
  reg n7500;
  reg n7503;
  reg n7506;
  reg n7509;
  reg [2:0] n7511;
  reg n7514;
  reg n7517;
  reg n7520;
  reg n7523;
  reg n7526;
  reg n7529;
  reg n7532;
  reg n7535;
  reg n7538;
  reg [2:0] n7541;
  reg n7544;
  reg n7547;
  reg n7550;
  reg n7553;
  reg n7556;
  reg n7559;
  reg n7562;
  reg n7565;
  reg n7568;
  reg n7571;
  reg n7574;
  reg n7577;
  reg n7580;
  reg n7583;
  reg n7586;
  reg n7589;
  reg n7592;
  reg n7595;
  reg [1:0] n7598;
  reg n7601;
  reg n7604;
  reg [1:0] n7607;
  reg n7610;
  reg n7613;
  reg n7615;
  reg n7618;
  reg n7621;
  wire n7624;
  wire n7626;
  wire n7628;
  wire n7629;
  wire [2:0] n7631;
  wire n7633;
  wire n7635;
  wire n7636;
  wire n7637;
  wire n7639;
  wire n7641;
  wire n7642;
  wire n7643;
  wire n7645;
  wire n7647;
  wire [2:0] n7649;
  wire n7652;
  wire n7654;
  wire n7655;
  wire n7657;
  wire n7659;
  wire [2:0] n7661;
  wire n7662;
  wire [3:0] n7663;
  wire [3:0] n7664;
  wire [3:0] n7665;
  wire n7666;
  wire n7667;
  localparam n7669 = 1'b0;
  localparam n7670 = 1'b0;
  wire [3:0] n7671;
  wire [3:0] n7672;
  assign mcycles = n7455; //(module output)
  assign tstates = n7661; //(module output)
  assign prefix = n7459; //(module output)
  assign inc_pc = n7657; //(module output)
  assign inc_wz = n7465; //(module output)
  assign incdec_16 = n7671; //(module output)
  assign read_to_reg = n7480; //(module output)
  assign read_to_acc = n7483; //(module output)
  assign set_busa_to = n7672; //(module output)
  assign set_busb_to = n7665; //(module output)
  assign alu_op = n7499; //(module output)
  assign save_alu = n7500; //(module output)
  assign rot_akku = n7503; //(module output)
  assign preservec = n7506; //(module output)
  assign arith16 = n7509; //(module output)
  assign set_addr_to = n7649; //(module output)
  assign iorq = n7514; //(module output)
  assign jump = n7517; //(module output)
  assign jumpe = n7520; //(module output)
  assign jumpxy = n7523; //(module output)
  assign call = n7526; //(module output)
  assign rstp = n7529; //(module output)
  assign ldz = n7532; //(module output)
  assign ldw = n7535; //(module output)
  assign ldsphl = n7538; //(module output)
  assign ldhlsp = n7669; //(module output)
  assign addspdd = n7670; //(module output)
  assign special_ld = n7541; //(module output)
  assign exchangedh = n7544; //(module output)
  assign exchangerp = n7547; //(module output)
  assign exchangeaf = n7550; //(module output)
  assign exchangers = n7553; //(module output)
  assign exchangewh = n7556; //(module output)
  assign i_djnz = n7559; //(module output)
  assign i_cpl = n7562; //(module output)
  assign i_ccf = n7565; //(module output)
  assign i_scf = n7568; //(module output)
  assign i_retn = n7571; //(module output)
  assign i_bt = n7574; //(module output)
  assign i_bc = n7577; //(module output)
  assign i_btr = n7580; //(module output)
  assign i_rld = n7583; //(module output)
  assign i_rrd = n7586; //(module output)
  assign i_inrc = n7589; //(module output)
  assign i_mulub = n7592; //(module output)
  assign i_mulu = n7595; //(module output)
  assign setwz = n7598; //(module output)
  assign setdi = n7601; //(module output)
  assign setei = n7604; //(module output)
  assign imode = n7607; //(module output)
  assign halt = n7610; //(module output)
  assign noread = n7667; //(module output)
  assign write = n7615; //(module output)
  assign no_pc = n7639; //(module output)
  assign xybit_undoc = n7621; //(module output)
  /*# upstream/rtl/T80/T80_MCode.vhd:200:26 */
  assign n2475 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:201:26 */
  assign n2476 = ir[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:202:28 */
  assign n2477 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:206:27 */
  assign n2479 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:206:17 */
  assign n2482 = n2479 ? 3'b100 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:219:35 */
  assign n2483 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:219:31 */
  assign n2485 = {1'b0, n2483};
  /*# upstream/rtl/T80/T80_MCode.vhd:276:17 */
  assign n2487 = ir == 8'b01000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:32 */
  assign n2489 = ir == 8'b01000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:32 */
  assign n2490 = n2487 | n2489;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:43 */
  assign n2492 = ir == 8'b01000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:43 */
  assign n2493 = n2490 | n2492;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:54 */
  assign n2495 = ir == 8'b01000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:54 */
  assign n2496 = n2493 | n2495;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:65 */
  assign n2498 = ir == 8'b01000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:65 */
  assign n2499 = n2496 | n2498;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:76 */
  assign n2501 = ir == 8'b01000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:76 */
  assign n2502 = n2499 | n2501;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:87 */
  assign n2504 = ir == 8'b01000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:276:87 */
  assign n2505 = n2502 | n2504;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:25 */
  assign n2507 = ir == 8'b01001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:25 */
  assign n2508 = n2505 | n2507;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:36 */
  assign n2510 = ir == 8'b01001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:36 */
  assign n2511 = n2508 | n2510;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:47 */
  assign n2513 = ir == 8'b01001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:47 */
  assign n2514 = n2511 | n2513;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:58 */
  assign n2516 = ir == 8'b01001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:58 */
  assign n2517 = n2514 | n2516;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:69 */
  assign n2519 = ir == 8'b01001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:69 */
  assign n2520 = n2517 | n2519;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:80 */
  assign n2522 = ir == 8'b01001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:80 */
  assign n2523 = n2520 | n2522;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:91 */
  assign n2525 = ir == 8'b01001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:277:91 */
  assign n2526 = n2523 | n2525;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:25 */
  assign n2528 = ir == 8'b01010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:25 */
  assign n2529 = n2526 | n2528;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:36 */
  assign n2531 = ir == 8'b01010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:36 */
  assign n2532 = n2529 | n2531;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:47 */
  assign n2534 = ir == 8'b01010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:47 */
  assign n2535 = n2532 | n2534;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:58 */
  assign n2537 = ir == 8'b01010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:58 */
  assign n2538 = n2535 | n2537;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:69 */
  assign n2540 = ir == 8'b01010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:69 */
  assign n2541 = n2538 | n2540;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:80 */
  assign n2543 = ir == 8'b01010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:80 */
  assign n2544 = n2541 | n2543;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:91 */
  assign n2546 = ir == 8'b01010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:278:91 */
  assign n2547 = n2544 | n2546;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:25 */
  assign n2549 = ir == 8'b01011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:25 */
  assign n2550 = n2547 | n2549;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:36 */
  assign n2552 = ir == 8'b01011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:36 */
  assign n2553 = n2550 | n2552;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:47 */
  assign n2555 = ir == 8'b01011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:47 */
  assign n2556 = n2553 | n2555;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:58 */
  assign n2558 = ir == 8'b01011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:58 */
  assign n2559 = n2556 | n2558;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:69 */
  assign n2561 = ir == 8'b01011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:69 */
  assign n2562 = n2559 | n2561;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:80 */
  assign n2564 = ir == 8'b01011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:80 */
  assign n2565 = n2562 | n2564;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:91 */
  assign n2567 = ir == 8'b01011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:279:91 */
  assign n2568 = n2565 | n2567;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:25 */
  assign n2570 = ir == 8'b01100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:25 */
  assign n2571 = n2568 | n2570;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:36 */
  assign n2573 = ir == 8'b01100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:36 */
  assign n2574 = n2571 | n2573;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:47 */
  assign n2576 = ir == 8'b01100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:47 */
  assign n2577 = n2574 | n2576;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:58 */
  assign n2579 = ir == 8'b01100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:58 */
  assign n2580 = n2577 | n2579;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:69 */
  assign n2582 = ir == 8'b01100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:69 */
  assign n2583 = n2580 | n2582;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:80 */
  assign n2585 = ir == 8'b01100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:80 */
  assign n2586 = n2583 | n2585;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:91 */
  assign n2588 = ir == 8'b01100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:280:91 */
  assign n2589 = n2586 | n2588;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:25 */
  assign n2591 = ir == 8'b01101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:25 */
  assign n2592 = n2589 | n2591;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:36 */
  assign n2594 = ir == 8'b01101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:36 */
  assign n2595 = n2592 | n2594;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:47 */
  assign n2597 = ir == 8'b01101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:47 */
  assign n2598 = n2595 | n2597;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:58 */
  assign n2600 = ir == 8'b01101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:58 */
  assign n2601 = n2598 | n2600;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:69 */
  assign n2603 = ir == 8'b01101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:69 */
  assign n2604 = n2601 | n2603;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:80 */
  assign n2606 = ir == 8'b01101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:80 */
  assign n2607 = n2604 | n2606;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:91 */
  assign n2609 = ir == 8'b01101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:281:91 */
  assign n2610 = n2607 | n2609;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:25 */
  assign n2612 = ir == 8'b01111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:25 */
  assign n2613 = n2610 | n2612;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:36 */
  assign n2615 = ir == 8'b01111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:36 */
  assign n2616 = n2613 | n2615;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:47 */
  assign n2618 = ir == 8'b01111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:47 */
  assign n2619 = n2616 | n2618;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:58 */
  assign n2621 = ir == 8'b01111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:58 */
  assign n2622 = n2619 | n2621;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:69 */
  assign n2624 = ir == 8'b01111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:69 */
  assign n2625 = n2622 | n2624;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:80 */
  assign n2627 = ir == 8'b01111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:80 */
  assign n2628 = n2625 | n2627;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:91 */
  assign n2630 = ir == 8'b01111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:282:91 */
  assign n2631 = n2628 | n2630;
  /*# upstream/rtl/T80/T80_MCode.vhd:291:30 */
  assign n2632 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:292:25 */
  assign n2634 = n2632 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:291:25 */
  always @*
    case (n2634)
      1'b1: n2637 = 1'b1;
      default: n2637 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:291:25 */
  always @*
    case (n2634)
      1'b1: n2640 = 1'b1;
      default: n2640 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:291:25 */
  always @*
    case (n2634)
      1'b1: n2642 = n2475;
      default: n2642 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:288:17 */
  assign n2644 = ir == 8'b00000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:32 */
  assign n2646 = ir == 8'b00001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:32 */
  assign n2647 = n2644 | n2646;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:43 */
  assign n2649 = ir == 8'b00010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:43 */
  assign n2650 = n2647 | n2649;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:54 */
  assign n2652 = ir == 8'b00011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:54 */
  assign n2653 = n2650 | n2652;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:65 */
  assign n2655 = ir == 8'b00100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:65 */
  assign n2656 = n2653 | n2655;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:76 */
  assign n2658 = ir == 8'b00101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:76 */
  assign n2659 = n2656 | n2658;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:87 */
  assign n2661 = ir == 8'b00111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:288:87 */
  assign n2662 = n2659 | n2661;
  /*# upstream/rtl/T80/T80_MCode.vhd:301:30 */
  assign n2663 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:302:25 */
  assign n2665 = n2663 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:304:25 */
  assign n2667 = n2663 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:301:25 */
  assign n2668 = {n2667, n2665};
  /*# upstream/rtl/T80/T80_MCode.vhd:301:25 */
  always @*
    case (n2668)
      2'b10: n2671 = 1'b1;
      2'b01: n2671 = 1'b0;
      default: n2671 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:301:25 */
  always @*
    case (n2668)
      2'b10: n2673 = n2475;
      2'b01: n2673 = 3'b000;
      default: n2673 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:301:25 */
  always @*
    case (n2668)
      2'b10: n2676 = 3'b111;
      2'b01: n2676 = 3'b010;
      default: n2676 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:298:17 */
  assign n2678 = ir == 8'b01000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:32 */
  assign n2680 = ir == 8'b01001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:32 */
  assign n2681 = n2678 | n2680;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:43 */
  assign n2683 = ir == 8'b01010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:43 */
  assign n2684 = n2681 | n2683;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:54 */
  assign n2686 = ir == 8'b01011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:54 */
  assign n2687 = n2684 | n2686;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:65 */
  assign n2689 = ir == 8'b01100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:65 */
  assign n2690 = n2687 | n2689;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:76 */
  assign n2692 = ir == 8'b01101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:76 */
  assign n2693 = n2690 | n2692;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:87 */
  assign n2695 = ir == 8'b01111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:298:87 */
  assign n2696 = n2693 | n2695;
  /*# upstream/rtl/T80/T80_MCode.vhd:312:30 */
  assign n2697 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:313:25 */
  assign n2700 = n2697 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:317:25 */
  assign n2702 = n2697 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  assign n2703 = {n2702, n2700};
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  always @*
    case (n2703)
      2'b10: n2705 = 3'b000;
      2'b01: n2705 = n2476;
      default: n2705 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  always @*
    case (n2703)
      2'b10: n2707 = 1'b0;
      2'b01: n2707 = 1'b0;
      default: n2707 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  always @*
    case (n2703)
      2'b10: n2710 = 3'b111;
      2'b01: n2710 = 3'b010;
      default: n2710 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  always @*
    case (n2703)
      2'b10: n2713 = 1'b1;
      2'b01: n2713 = 1'b0;
      default: n2713 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:309:17 */
  assign n2715 = ir == 8'b01110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:32 */
  assign n2717 = ir == 8'b01110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:32 */
  assign n2718 = n2715 | n2717;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:43 */
  assign n2720 = ir == 8'b01110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:43 */
  assign n2721 = n2718 | n2720;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:54 */
  assign n2723 = ir == 8'b01110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:54 */
  assign n2724 = n2721 | n2723;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:65 */
  assign n2726 = ir == 8'b01110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:65 */
  assign n2727 = n2724 | n2726;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:76 */
  assign n2729 = ir == 8'b01110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:76 */
  assign n2730 = n2727 | n2729;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:87 */
  assign n2732 = ir == 8'b01110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:309:87 */
  assign n2733 = n2730 | n2732;
  /*# upstream/rtl/T80/T80_MCode.vhd:324:30 */
  assign n2734 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:325:25 */
  assign n2737 = n2734 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:330:25 */
  assign n2739 = n2734 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  assign n2740 = {n2739, n2737};
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  always @*
    case (n2740)
      2'b10: n2743 = 1'b0;
      2'b01: n2743 = 1'b1;
      default: n2743 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  always @*
    case (n2740)
      2'b10: n2745 = 3'b000;
      2'b01: n2745 = n2476;
      default: n2745 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  always @*
    case (n2740)
      2'b10: n2747 = 1'b0;
      2'b01: n2747 = 1'b0;
      default: n2747 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  always @*
    case (n2740)
      2'b10: n2750 = 3'b111;
      2'b01: n2750 = 3'b010;
      default: n2750 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  always @*
    case (n2740)
      2'b10: n2753 = 1'b1;
      2'b01: n2753 = 1'b0;
      default: n2753 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:321:17 */
  assign n2755 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:337:30 */
  assign n2756 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:338:25 */
  assign n2758 = n2756 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:340:25 */
  assign n2760 = n2756 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:337:25 */
  assign n2761 = {n2760, n2758};
  /*# upstream/rtl/T80/T80_MCode.vhd:337:25 */
  always @*
    case (n2761)
      2'b10: n2764 = 1'b1;
      2'b01: n2764 = 1'b0;
      default: n2764 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:337:25 */
  always @*
    case (n2761)
      2'b10: n2767 = 3'b111;
      2'b01: n2767 = 3'b000;
      default: n2767 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:334:17 */
  assign n2769 = ir == 8'b00001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:347:30 */
  assign n2770 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:348:25 */
  assign n2772 = n2770 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:350:25 */
  assign n2774 = n2770 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:347:25 */
  assign n2775 = {n2774, n2772};
  /*# upstream/rtl/T80/T80_MCode.vhd:347:25 */
  always @*
    case (n2775)
      2'b10: n2778 = 1'b1;
      2'b01: n2778 = 1'b0;
      default: n2778 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:347:25 */
  always @*
    case (n2775)
      2'b10: n2781 = 3'b111;
      2'b01: n2781 = 3'b001;
      default: n2781 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:344:17 */
  assign n2783 = ir == 8'b00011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:369:38 */
  assign n2784 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:370:33 */
  assign n2786 = n2784 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:373:33 */
  assign n2788 = n2784 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:376:33 */
  assign n2790 = n2784 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:369:33 */
  assign n2791 = {n2790, n2788, n2786};
  /*# upstream/rtl/T80/T80_MCode.vhd:369:33 */
  always @*
    case (n2791)
      3'b100: n2795 = 1'b0;
      3'b010: n2795 = 1'b1;
      3'b001: n2795 = 1'b1;
      default: n2795 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:369:33 */
  always @*
    case (n2791)
      3'b100: n2798 = 1'b1;
      3'b010: n2798 = 1'b0;
      3'b001: n2798 = 1'b0;
      default: n2798 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:369:33 */
  always @*
    case (n2791)
      3'b100: n2801 = 3'b111;
      3'b010: n2801 = 3'b110;
      3'b001: n2801 = 3'b111;
      default: n2801 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:369:33 */
  always @*
    case (n2791)
      3'b100: n2804 = 1'b0;
      3'b010: n2804 = 1'b0;
      3'b001: n2804 = 1'b1;
      default: n2804 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:354:17 */
  assign n2806 = ir == 8'b00111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:384:30 */
  assign n2807 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:385:25 */
  assign n2809 = n2807 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:389:25 */
  assign n2811 = n2807 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  assign n2812 = {n2811, n2809};
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  always @*
    case (n2812)
      2'b10: n2815 = 4'b0000;
      2'b01: n2815 = 4'b0111;
      default: n2815 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  always @*
    case (n2812)
      2'b10: n2818 = 3'b111;
      2'b01: n2818 = 3'b000;
      default: n2818 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  always @*
    case (n2812)
      2'b10: n2821 = 2'b00;
      2'b01: n2821 = 2'b10;
      default: n2821 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  always @*
    case (n2812)
      2'b10: n2824 = 1'b1;
      2'b01: n2824 = 1'b0;
      default: n2824 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:381:17 */
  assign n2826 = ir == 8'b00000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:396:30 */
  assign n2827 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:397:25 */
  assign n2829 = n2827 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:401:25 */
  assign n2831 = n2827 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  assign n2832 = {n2831, n2829};
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  always @*
    case (n2832)
      2'b10: n2835 = 4'b0000;
      2'b01: n2835 = 4'b0111;
      default: n2835 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  always @*
    case (n2832)
      2'b10: n2838 = 3'b111;
      2'b01: n2838 = 3'b001;
      default: n2838 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  always @*
    case (n2832)
      2'b10: n2841 = 2'b00;
      2'b01: n2841 = 2'b10;
      default: n2841 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  always @*
    case (n2832)
      2'b10: n2844 = 1'b1;
      2'b01: n2844 = 1'b0;
      default: n2844 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:393:17 */
  assign n2846 = ir == 8'b00010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:421:38 */
  assign n2847 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:422:33 */
  assign n2849 = n2847 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:425:33 */
  assign n2851 = n2847 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:430:33 */
  assign n2853 = n2847 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  assign n2854 = {n2853, n2851, n2849};
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2858 = 1'b0;
      3'b010: n2858 = 1'b1;
      3'b001: n2858 = 1'b1;
      default: n2858 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2861 = 4'b0000;
      3'b010: n2861 = 4'b0111;
      3'b001: n2861 = 4'b0000;
      default: n2861 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2864 = 3'b111;
      3'b010: n2864 = 3'b110;
      3'b001: n2864 = 3'b111;
      default: n2864 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2867 = 1'b0;
      3'b010: n2867 = 1'b0;
      3'b001: n2867 = 1'b1;
      default: n2867 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2870 = 2'b00;
      3'b010: n2870 = 2'b10;
      3'b001: n2870 = 2'b00;
      default: n2870 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  always @*
    case (n2854)
      3'b100: n2873 = 1'b1;
      3'b010: n2873 = 1'b0;
      3'b001: n2873 = 1'b0;
      default: n2873 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:405:17 */
  assign n2875 = ir == 8'b00110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:440:30 */
  assign n2876 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:444:42 */
  assign n2878 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:444:33 */
  assign n2880 = {n2477, 1'b1};
  /*# upstream/rtl/T80/T80_MCode.vhd:444:33 */
  assign n2882 = n2878 ? 3'b000 : n2880;
  /*# upstream/rtl/T80/T80_MCode.vhd:444:33 */
  assign n2885 = n2878 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:441:25 */
  assign n2887 = n2876 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:453:42 */
  assign n2889 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:453:33 */
  assign n2891 = {n2477, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:453:33 */
  assign n2893 = n2889 ? 3'b001 : n2891;
  /*# upstream/rtl/T80/T80_MCode.vhd:453:33 */
  assign n2896 = n2889 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:450:25 */
  assign n2898 = n2876 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:440:25 */
  assign n2899 = {n2898, n2887};
  /*# upstream/rtl/T80/T80_MCode.vhd:440:25 */
  always @*
    case (n2899)
      2'b10: n2903 = 1'b1;
      2'b01: n2903 = 1'b1;
      default: n2903 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:440:25 */
  always @*
    case (n2899)
      2'b10: n2907 = 1'b1;
      2'b01: n2907 = 1'b1;
      default: n2907 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:440:25 */
  always @*
    case (n2899)
      2'b10: n2909 = n2893;
      2'b01: n2909 = n2882;
      default: n2909 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:440:25 */
  always @*
    case (n2899)
      2'b10: n2911 = n2896;
      2'b01: n2911 = n2885;
      default: n2911 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:437:17 */
  assign n2913 = ir == 8'b00000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:32 */
  assign n2915 = ir == 8'b00010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:32 */
  assign n2916 = n2913 | n2915;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:43 */
  assign n2918 = ir == 8'b00100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:43 */
  assign n2919 = n2916 | n2918;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:54 */
  assign n2921 = ir == 8'b00110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:437:54 */
  assign n2922 = n2919 | n2921;
  /*# upstream/rtl/T80/T80_MCode.vhd:476:38 */
  assign n2923 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:477:33 */
  assign n2925 = n2923 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:480:33 */
  assign n2927 = n2923 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:484:33 */
  assign n2930 = n2923 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:489:33 */
  assign n2933 = n2923 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  assign n2934 = {n2933, n2930, n2927, n2925};
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2938 = 1'b0;
      4'b0100: n2938 = 1'b0;
      4'b0010: n2938 = 1'b1;
      4'b0001: n2938 = 1'b1;
      default: n2938 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2941 = 1'b0;
      4'b0100: n2941 = 1'b1;
      4'b0010: n2941 = 1'b0;
      4'b0001: n2941 = 1'b0;
      default: n2941 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2945 = 1'b1;
      4'b0100: n2945 = 1'b1;
      4'b0010: n2945 = 1'b0;
      4'b0001: n2945 = 1'b0;
      default: n2945 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2947 = 3'b100;
      4'b0100: n2947 = 3'b101;
      4'b0010: n2947 = 3'b000;
      4'b0001: n2947 = 3'b000;
      default: n2947 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2951 = 3'b111;
      4'b0100: n2951 = 3'b110;
      4'b0010: n2951 = 3'b110;
      4'b0001: n2951 = 3'b111;
      default: n2951 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2954 = 1'b0;
      4'b0100: n2954 = 1'b0;
      4'b0010: n2954 = 1'b0;
      4'b0001: n2954 = 1'b1;
      default: n2954 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:476:33 */
  always @*
    case (n2934)
      4'b1000: n2957 = 1'b0;
      4'b0100: n2957 = 1'b0;
      4'b0010: n2957 = 1'b1;
      4'b0001: n2957 = 1'b0;
      default: n2957 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:461:17 */
  assign n2959 = ir == 8'b00101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:511:38 */
  assign n2960 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:512:33 */
  assign n2962 = n2960 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:515:33 */
  assign n2964 = n2960 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:520:33 */
  assign n2966 = n2960 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:525:33 */
  assign n2968 = n2960 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  assign n2969 = {n2968, n2966, n2964, n2962};
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2973 = 1'b0;
      4'b0100: n2973 = 1'b0;
      4'b0010: n2973 = 1'b1;
      4'b0001: n2973 = 1'b1;
      default: n2973 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2976 = 1'b0;
      4'b0100: n2976 = 1'b1;
      4'b0010: n2976 = 1'b0;
      4'b0001: n2976 = 1'b0;
      default: n2976 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2980 = 4'b0000;
      4'b0100: n2980 = 4'b0100;
      4'b0010: n2980 = 4'b0101;
      4'b0001: n2980 = 4'b0000;
      default: n2980 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2984 = 3'b111;
      4'b0100: n2984 = 3'b110;
      4'b0010: n2984 = 3'b110;
      4'b0001: n2984 = 3'b111;
      default: n2984 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2987 = 1'b0;
      4'b0100: n2987 = 1'b0;
      4'b0010: n2987 = 1'b0;
      4'b0001: n2987 = 1'b1;
      default: n2987 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2990 = 1'b0;
      4'b0100: n2990 = 1'b0;
      4'b0010: n2990 = 1'b1;
      4'b0001: n2990 = 1'b0;
      default: n2990 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  always @*
    case (n2969)
      4'b1000: n2994 = 1'b1;
      4'b0100: n2994 = 1'b1;
      4'b0010: n2994 = 1'b0;
      4'b0001: n2994 = 1'b0;
      default: n2994 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:495:17 */
  assign n2996 = ir == 8'b00100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:530:17 */
  assign n2998 = ir == 8'b11111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:574:38 */
  assign n2999 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:579:50 */
  assign n3001 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:579:41 */
  assign n3004 = {1'b0, n2477, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:579:41 */
  assign n3006 = n3001 ? 4'b0111 : n3004;
  /*# upstream/rtl/T80/T80_MCode.vhd:575:33 */
  assign n3008 = n2999 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:589:50 */
  assign n3010 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:589:41 */
  assign n3013 = {1'b0, n2477, 1'b1};
  /*# upstream/rtl/T80/T80_MCode.vhd:589:41 */
  assign n3015 = n3010 ? 4'b1011 : n3013;
  /*# upstream/rtl/T80/T80_MCode.vhd:586:33 */
  assign n3017 = n2999 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:597:33 */
  assign n3019 = n2999 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n3020 = {n3019, n3017, n3008};
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  always @*
    case (n3020)
      3'b100: n3022 = n2482;
      3'b010: n3022 = n2482;
      3'b001: n3022 = 3'b101;
      default: n3022 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  always @*
    case (n3020)
      3'b100: n3026 = 4'b0000;
      3'b010: n3026 = 4'b1111;
      3'b001: n3026 = 4'b1111;
      default: n3026 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  always @*
    case (n3020)
      3'b100: n3028 = 4'b0000;
      3'b010: n3028 = n3015;
      3'b001: n3028 = n3006;
      default: n3028 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  always @*
    case (n3020)
      3'b100: n3032 = 3'b111;
      3'b010: n3032 = 3'b101;
      3'b001: n3032 = 3'b101;
      default: n3032 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  always @*
    case (n3020)
      3'b100: n3036 = 1'b1;
      3'b010: n3036 = 1'b1;
      3'b001: n3036 = 1'b0;
      default: n3036 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:541:17 */
  assign n3038 = ir == 8'b11000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:32 */
  assign n3040 = ir == 8'b11010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:32 */
  assign n3041 = n3038 | n3040;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:43 */
  assign n3043 = ir == 8'b11100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:43 */
  assign n3044 = n3041 | n3043;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:54 */
  assign n3046 = ir == 8'b11110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:541:54 */
  assign n3047 = n3044 | n3046;
  /*# upstream/rtl/T80/T80_MCode.vhd:605:30 */
  assign n3048 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:606:25 */
  assign n3050 = n3048 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:612:42 */
  assign n3052 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:612:33 */
  assign n3054 = {n2477, 1'b1};
  /*# upstream/rtl/T80/T80_MCode.vhd:612:33 */
  assign n3056 = n3052 ? 3'b011 : n3054;
  /*# upstream/rtl/T80/T80_MCode.vhd:612:33 */
  assign n3059 = n3052 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:608:25 */
  assign n3061 = n3048 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:621:42 */
  assign n3063 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:621:33 */
  assign n3065 = {n2477, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:621:33 */
  assign n3067 = n3063 ? 3'b111 : n3065;
  /*# upstream/rtl/T80/T80_MCode.vhd:621:33 */
  assign n3070 = n3063 ? 1'b0 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:618:25 */
  assign n3072 = n3048 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  assign n3073 = {n3072, n3061, n3050};
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  always @*
    case (n3073)
      3'b100: n3077 = 4'b0111;
      3'b010: n3077 = 4'b0111;
      3'b001: n3077 = 4'b0000;
      default: n3077 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  always @*
    case (n3073)
      3'b100: n3081 = 1'b1;
      3'b010: n3081 = 1'b1;
      3'b001: n3081 = 1'b0;
      default: n3081 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  always @*
    case (n3073)
      3'b100: n3083 = n3067;
      3'b010: n3083 = n3056;
      3'b001: n3083 = 3'b000;
      default: n3083 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  always @*
    case (n3073)
      3'b100: n3085 = n3070;
      3'b010: n3085 = n3059;
      3'b001: n3085 = 1'b0;
      default: n3085 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  always @*
    case (n3073)
      3'b100: n3089 = 3'b111;
      3'b010: n3089 = 3'b101;
      3'b001: n3089 = 3'b101;
      default: n3089 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:602:17 */
  assign n3091 = ir == 8'b11000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:32 */
  assign n3093 = ir == 8'b11010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:32 */
  assign n3094 = n3091 | n3093;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:43 */
  assign n3096 = ir == 8'b11100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:43 */
  assign n3097 = n3094 | n3096;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:54 */
  assign n3099 = ir == 8'b11110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:602:54 */
  assign n3100 = n3097 | n3099;
  /*# upstream/rtl/T80/T80_MCode.vhd:631:17 */
  assign n3102 = ir == 8'b11101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:636:17 */
  assign n3104 = ir == 8'b00001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:662:17 */
  assign n3106 = ir == 8'b11011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:688:38 */
  assign n3107 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:689:33 */
  assign n3109 = n3107 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:691:33 */
  assign n3111 = n3107 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:695:33 */
  assign n3113 = n3107 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:700:33 */
  assign n3115 = n3107 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:705:33 */
  assign n3117 = n3107 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n3118 = {n3117, n3115, n3113, n3111, n3109};
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3121 = 3'b101;
      5'b01000: n3121 = n2482;
      5'b00100: n3121 = 3'b100;
      5'b00010: n3121 = n2482;
      5'b00001: n3121 = n2482;
      default: n3121 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3125 = 4'b0000;
      5'b01000: n3125 = 4'b1111;
      5'b00100: n3125 = 4'b0000;
      5'b00010: n3125 = 4'b0111;
      5'b00001: n3125 = 4'b0000;
      default: n3125 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3129 = 4'b0000;
      5'b01000: n3129 = 4'b0101;
      5'b00100: n3129 = 4'b0100;
      5'b00010: n3129 = 4'b0000;
      5'b00001: n3129 = 4'b0000;
      default: n3129 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3135 = 3'b111;
      5'b01000: n3135 = 3'b101;
      5'b00100: n3135 = 3'b101;
      5'b00010: n3135 = 3'b101;
      5'b00001: n3135 = 3'b101;
      default: n3135 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3138 = 1'b0;
      5'b01000: n3138 = 1'b0;
      5'b00100: n3138 = 1'b0;
      5'b00010: n3138 = 1'b1;
      5'b00001: n3138 = 1'b0;
      default: n3138 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3141 = 1'b0;
      5'b01000: n3141 = 1'b0;
      5'b00100: n3141 = 1'b1;
      5'b00010: n3141 = 1'b0;
      5'b00001: n3141 = 1'b0;
      default: n3141 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3144 = 1'b1;
      5'b01000: n3144 = 1'b0;
      5'b00100: n3144 = 1'b0;
      5'b00010: n3144 = 1'b0;
      5'b00001: n3144 = 1'b0;
      default: n3144 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  always @*
    case (n3118)
      5'b10000: n3148 = 1'b1;
      5'b01000: n3148 = 1'b1;
      5'b00100: n3148 = 1'b0;
      5'b00010: n3148 = 1'b0;
      5'b00001: n3148 = 1'b0;
      default: n3148 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:684:17 */
  assign n3150 = ir == 8'b11100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:17 */
  assign n3153 = ir == 8'b10000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:32 */
  assign n3155 = ir == 8'b10000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:32 */
  assign n3156 = n3153 | n3155;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:43 */
  assign n3158 = ir == 8'b10000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:43 */
  assign n3159 = n3156 | n3158;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:54 */
  assign n3161 = ir == 8'b10000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:54 */
  assign n3162 = n3159 | n3161;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:65 */
  assign n3164 = ir == 8'b10000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:65 */
  assign n3165 = n3162 | n3164;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:76 */
  assign n3167 = ir == 8'b10000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:76 */
  assign n3168 = n3165 | n3167;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:87 */
  assign n3170 = ir == 8'b10000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:714:87 */
  assign n3171 = n3168 | n3170;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:25 */
  assign n3173 = ir == 8'b10001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:25 */
  assign n3174 = n3171 | n3173;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:36 */
  assign n3176 = ir == 8'b10001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:36 */
  assign n3177 = n3174 | n3176;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:47 */
  assign n3179 = ir == 8'b10001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:47 */
  assign n3180 = n3177 | n3179;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:58 */
  assign n3182 = ir == 8'b10001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:58 */
  assign n3183 = n3180 | n3182;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:69 */
  assign n3185 = ir == 8'b10001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:69 */
  assign n3186 = n3183 | n3185;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:80 */
  assign n3188 = ir == 8'b10001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:80 */
  assign n3189 = n3186 | n3188;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:91 */
  assign n3191 = ir == 8'b10001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:715:91 */
  assign n3192 = n3189 | n3191;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:25 */
  assign n3194 = ir == 8'b10010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:25 */
  assign n3195 = n3192 | n3194;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:36 */
  assign n3197 = ir == 8'b10010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:36 */
  assign n3198 = n3195 | n3197;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:47 */
  assign n3200 = ir == 8'b10010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:47 */
  assign n3201 = n3198 | n3200;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:58 */
  assign n3203 = ir == 8'b10010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:58 */
  assign n3204 = n3201 | n3203;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:69 */
  assign n3206 = ir == 8'b10010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:69 */
  assign n3207 = n3204 | n3206;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:80 */
  assign n3209 = ir == 8'b10010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:80 */
  assign n3210 = n3207 | n3209;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:91 */
  assign n3212 = ir == 8'b10010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:716:91 */
  assign n3213 = n3210 | n3212;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:25 */
  assign n3215 = ir == 8'b10011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:25 */
  assign n3216 = n3213 | n3215;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:36 */
  assign n3218 = ir == 8'b10011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:36 */
  assign n3219 = n3216 | n3218;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:47 */
  assign n3221 = ir == 8'b10011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:47 */
  assign n3222 = n3219 | n3221;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:58 */
  assign n3224 = ir == 8'b10011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:58 */
  assign n3225 = n3222 | n3224;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:69 */
  assign n3227 = ir == 8'b10011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:69 */
  assign n3228 = n3225 | n3227;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:80 */
  assign n3230 = ir == 8'b10011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:80 */
  assign n3231 = n3228 | n3230;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:91 */
  assign n3233 = ir == 8'b10011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:717:91 */
  assign n3234 = n3231 | n3233;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:25 */
  assign n3236 = ir == 8'b10100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:25 */
  assign n3237 = n3234 | n3236;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:36 */
  assign n3239 = ir == 8'b10100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:36 */
  assign n3240 = n3237 | n3239;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:47 */
  assign n3242 = ir == 8'b10100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:47 */
  assign n3243 = n3240 | n3242;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:58 */
  assign n3245 = ir == 8'b10100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:58 */
  assign n3246 = n3243 | n3245;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:69 */
  assign n3248 = ir == 8'b10100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:69 */
  assign n3249 = n3246 | n3248;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:80 */
  assign n3251 = ir == 8'b10100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:80 */
  assign n3252 = n3249 | n3251;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:91 */
  assign n3254 = ir == 8'b10100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:718:91 */
  assign n3255 = n3252 | n3254;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:25 */
  assign n3257 = ir == 8'b10101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:25 */
  assign n3258 = n3255 | n3257;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:36 */
  assign n3260 = ir == 8'b10101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:36 */
  assign n3261 = n3258 | n3260;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:47 */
  assign n3263 = ir == 8'b10101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:47 */
  assign n3264 = n3261 | n3263;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:58 */
  assign n3266 = ir == 8'b10101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:58 */
  assign n3267 = n3264 | n3266;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:69 */
  assign n3269 = ir == 8'b10101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:69 */
  assign n3270 = n3267 | n3269;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:80 */
  assign n3272 = ir == 8'b10101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:80 */
  assign n3273 = n3270 | n3272;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:91 */
  assign n3275 = ir == 8'b10101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:719:91 */
  assign n3276 = n3273 | n3275;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:25 */
  assign n3278 = ir == 8'b10110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:25 */
  assign n3279 = n3276 | n3278;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:36 */
  assign n3281 = ir == 8'b10110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:36 */
  assign n3282 = n3279 | n3281;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:47 */
  assign n3284 = ir == 8'b10110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:47 */
  assign n3285 = n3282 | n3284;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:58 */
  assign n3287 = ir == 8'b10110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:58 */
  assign n3288 = n3285 | n3287;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:69 */
  assign n3290 = ir == 8'b10110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:69 */
  assign n3291 = n3288 | n3290;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:80 */
  assign n3293 = ir == 8'b10110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:80 */
  assign n3294 = n3291 | n3293;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:91 */
  assign n3296 = ir == 8'b10110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:720:91 */
  assign n3297 = n3294 | n3296;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:25 */
  assign n3299 = ir == 8'b10111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:25 */
  assign n3300 = n3297 | n3299;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:36 */
  assign n3302 = ir == 8'b10111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:36 */
  assign n3303 = n3300 | n3302;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:47 */
  assign n3305 = ir == 8'b10111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:47 */
  assign n3306 = n3303 | n3305;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:58 */
  assign n3308 = ir == 8'b10111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:58 */
  assign n3309 = n3306 | n3308;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:69 */
  assign n3311 = ir == 8'b10111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:69 */
  assign n3312 = n3309 | n3311;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:80 */
  assign n3314 = ir == 8'b10111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:80 */
  assign n3315 = n3312 | n3314;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:91 */
  assign n3317 = ir == 8'b10111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:721:91 */
  assign n3318 = n3315 | n3317;
  /*# upstream/rtl/T80/T80_MCode.vhd:744:30 */
  assign n3319 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:745:25 */
  assign n3321 = n3319 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:747:25 */
  assign n3324 = n3319 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  assign n3325 = {n3324, n3321};
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  always @*
    case (n3325)
      2'b10: n3328 = 1'b1;
      2'b01: n3328 = 1'b0;
      default: n3328 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  always @*
    case (n3325)
      2'b10: n3330 = 3'b111;
      2'b01: n3330 = 3'b000;
      default: n3330 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  always @*
    case (n3325)
      2'b10: n3332 = n2476;
      2'b01: n3332 = 3'b000;
      default: n3332 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  always @*
    case (n3325)
      2'b10: n3335 = 1'b1;
      2'b01: n3335 = 1'b0;
      default: n3335 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  always @*
    case (n3325)
      2'b10: n3338 = 3'b111;
      2'b01: n3338 = 3'b010;
      default: n3338 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:734:17 */
  assign n3340 = ir == 8'b10000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:32 */
  assign n3342 = ir == 8'b10001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:32 */
  assign n3343 = n3340 | n3342;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:43 */
  assign n3345 = ir == 8'b10010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:43 */
  assign n3346 = n3343 | n3345;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:54 */
  assign n3348 = ir == 8'b10011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:54 */
  assign n3349 = n3346 | n3348;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:65 */
  assign n3351 = ir == 8'b10100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:65 */
  assign n3352 = n3349 | n3351;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:76 */
  assign n3354 = ir == 8'b10101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:76 */
  assign n3355 = n3352 | n3354;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:87 */
  assign n3357 = ir == 8'b10110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:87 */
  assign n3358 = n3355 | n3357;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:98 */
  assign n3360 = ir == 8'b10111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:734:98 */
  assign n3361 = n3358 | n3360;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:35 */
  assign n3363 = mcycle == 3'b010;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n3367 = n3363 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n3370 = n3363 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n3372 = n3363 ? 3'b111 : 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n3374 = n3363 ? n2476 : 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n3377 = n3363 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:17 */
  assign n3379 = ir == 8'b11000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:32 */
  assign n3381 = ir == 8'b11001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:32 */
  assign n3382 = n3379 | n3381;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:43 */
  assign n3384 = ir == 8'b11010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:43 */
  assign n3385 = n3382 | n3384;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:54 */
  assign n3387 = ir == 8'b11011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:54 */
  assign n3388 = n3385 | n3387;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:65 */
  assign n3390 = ir == 8'b11100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:65 */
  assign n3391 = n3388 | n3390;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:76 */
  assign n3393 = ir == 8'b11101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:76 */
  assign n3394 = n3391 | n3393;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:87 */
  assign n3396 = ir == 8'b11110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:87 */
  assign n3397 = n3394 | n3396;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:98 */
  assign n3399 = ir == 8'b11111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:754:98 */
  assign n3400 = n3397 | n3399;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:17 */
  assign n3402 = ir == 8'b00000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:32 */
  assign n3404 = ir == 8'b00001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:32 */
  assign n3405 = n3402 | n3404;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:43 */
  assign n3407 = ir == 8'b00010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:43 */
  assign n3408 = n3405 | n3407;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:54 */
  assign n3410 = ir == 8'b00011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:54 */
  assign n3411 = n3408 | n3410;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:65 */
  assign n3413 = ir == 8'b00100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:65 */
  assign n3414 = n3411 | n3413;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:76 */
  assign n3416 = ir == 8'b00101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:76 */
  assign n3417 = n3414 | n3416;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:87 */
  assign n3419 = ir == 8'b00111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:771:87 */
  assign n3420 = n3417 | n3419;
  /*# upstream/rtl/T80/T80_MCode.vhd:782:30 */
  assign n3421 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:783:25 */
  assign n3423 = n3421 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:785:25 */
  assign n3425 = n3421 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:794:25 */
  assign n3427 = n3421 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  assign n3428 = {n3427, n3425, n3423};
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3430 = n2482;
      3'b010: n3430 = 3'b100;
      3'b001: n3430 = n2482;
      default: n3430 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3433 = 1'b0;
      3'b010: n3433 = 1'b1;
      3'b001: n3433 = 1'b0;
      default: n3433 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3435 = 3'b000;
      3'b010: n3435 = n2475;
      3'b001: n3435 = 3'b000;
      default: n3435 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3438 = 4'b0000;
      3'b010: n3438 = 4'b1010;
      3'b001: n3438 = 4'b0000;
      default: n3438 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3440 = n2485;
      3'b010: n3440 = 4'b0000;
      3'b001: n3440 = n2485;
      default: n3440 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3443 = 1'b0;
      3'b010: n3443 = 1'b1;
      3'b001: n3443 = 1'b0;
      default: n3443 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3446 = 1'b0;
      3'b010: n3446 = 1'b1;
      3'b001: n3446 = 1'b0;
      default: n3446 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3450 = 3'b111;
      3'b010: n3450 = 3'b010;
      3'b001: n3450 = 3'b010;
      default: n3450 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  always @*
    case (n3428)
      3'b100: n3453 = 1'b1;
      3'b010: n3453 = 1'b0;
      3'b001: n3453 = 1'b0;
      default: n3453 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:779:17 */
  assign n3455 = ir == 8'b00110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:17 */
  assign n3457 = ir == 8'b00000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:32 */
  assign n3459 = ir == 8'b00001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:32 */
  assign n3460 = n3457 | n3459;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:43 */
  assign n3462 = ir == 8'b00010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:43 */
  assign n3463 = n3460 | n3462;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:54 */
  assign n3465 = ir == 8'b00011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:54 */
  assign n3466 = n3463 | n3465;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:65 */
  assign n3468 = ir == 8'b00100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:65 */
  assign n3469 = n3466 | n3468;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:76 */
  assign n3471 = ir == 8'b00101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:76 */
  assign n3472 = n3469 | n3471;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:87 */
  assign n3474 = ir == 8'b00111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:798:87 */
  assign n3475 = n3472 | n3474;
  /*# upstream/rtl/T80/T80_MCode.vhd:809:30 */
  assign n3476 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:810:25 */
  assign n3478 = n3476 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:812:25 */
  assign n3480 = n3476 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:821:25 */
  assign n3482 = n3476 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  assign n3483 = {n3482, n3480, n3478};
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3485 = n2482;
      3'b010: n3485 = 3'b100;
      3'b001: n3485 = n2482;
      default: n3485 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3488 = 1'b0;
      3'b010: n3488 = 1'b1;
      3'b001: n3488 = 1'b0;
      default: n3488 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3490 = 3'b000;
      3'b010: n3490 = n2475;
      3'b001: n3490 = 3'b000;
      default: n3490 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3493 = 4'b0000;
      3'b010: n3493 = 4'b1010;
      3'b001: n3493 = 4'b0000;
      default: n3493 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3495 = n2485;
      3'b010: n3495 = 4'b0010;
      3'b001: n3495 = n2485;
      default: n3495 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3498 = 1'b0;
      3'b010: n3498 = 1'b1;
      3'b001: n3498 = 1'b0;
      default: n3498 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3501 = 1'b0;
      3'b010: n3501 = 1'b1;
      3'b001: n3501 = 1'b0;
      default: n3501 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3505 = 3'b111;
      3'b010: n3505 = 3'b010;
      3'b001: n3505 = 3'b010;
      default: n3505 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  always @*
    case (n3483)
      3'b100: n3508 = 1'b1;
      3'b010: n3508 = 1'b0;
      3'b001: n3508 = 1'b0;
      default: n3508 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:806:17 */
  assign n3510 = ir == 8'b00110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:827:17 */
  assign n3513 = ir == 8'b00100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:833:17 */
  assign n3515 = ir == 8'b00101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:836:17 */
  assign n3517 = ir == 8'b00111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:839:17 */
  assign n3519 = ir == 8'b00110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:846:38 */
  assign n3520 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:847:33 */
  assign n3522 = n3520 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:852:33 */
  assign n3524 = n3520 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:857:33 */
  assign n3526 = n3520 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  assign n3527 = {n3526, n3524, n3522};
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  always @*
    case (n3527)
      3'b100: n3529 = n2482;
      3'b010: n3529 = n2482;
      3'b001: n3529 = 3'b101;
      default: n3529 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  always @*
    case (n3527)
      3'b100: n3533 = 4'b0000;
      3'b010: n3533 = 4'b1111;
      3'b001: n3533 = 4'b1111;
      default: n3533 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  always @*
    case (n3527)
      3'b100: n3537 = 4'b0000;
      3'b010: n3537 = 4'b1100;
      3'b001: n3537 = 4'b1101;
      default: n3537 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  always @*
    case (n3527)
      3'b100: n3541 = 3'b111;
      3'b010: n3541 = 3'b101;
      3'b001: n3541 = 3'b101;
      default: n3541 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:846:33 */
  always @*
    case (n3527)
      3'b100: n3545 = 1'b1;
      3'b010: n3545 = 1'b1;
      3'b001: n3545 = 1'b0;
      default: n3545 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:46 */
  assign n3546 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:885:41 */
  assign n3548 = n3546 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:890:41 */
  assign n3550 = n3546 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:896:41 */
  assign n3552 = n3546 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:899:41 */
  assign n3554 = n3546 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:902:41 */
  assign n3556 = n3546 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  assign n3557 = {n3556, n3554, n3552, n3550, n3548};
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3559 = n2482;
      5'b01000: n3559 = n2482;
      5'b00100: n3559 = n2482;
      5'b00010: n3559 = n2482;
      5'b00001: n3559 = 3'b101;
      default: n3559 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3562 = 1'b0;
      5'b01000: n3562 = 1'b1;
      5'b00100: n3562 = 1'b0;
      5'b00010: n3562 = 1'b0;
      5'b00001: n3562 = 1'b0;
      default: n3562 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3566 = 4'b0000;
      5'b01000: n3566 = 4'b0000;
      5'b00100: n3566 = 4'b0000;
      5'b00010: n3566 = 4'b1111;
      5'b00001: n3566 = 4'b1111;
      default: n3566 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3570 = 4'b0000;
      5'b01000: n3570 = 4'b0000;
      5'b00100: n3570 = 4'b0000;
      5'b00010: n3570 = 4'b1100;
      5'b00001: n3570 = 4'b1101;
      default: n3570 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3574 = 3'b111;
      5'b01000: n3574 = 3'b111;
      5'b00100: n3574 = 3'b111;
      5'b00010: n3574 = 3'b101;
      5'b00001: n3574 = 3'b101;
      default: n3574 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3577 = 1'b1;
      5'b01000: n3577 = 1'b0;
      5'b00100: n3577 = 1'b0;
      5'b00010: n3577 = 1'b0;
      5'b00001: n3577 = 1'b0;
      default: n3577 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3580 = 1'b0;
      5'b01000: n3580 = 1'b1;
      5'b00100: n3580 = 1'b0;
      5'b00010: n3580 = 1'b0;
      5'b00001: n3580 = 1'b0;
      default: n3580 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:884:41 */
  always @*
    case (n3557)
      5'b10000: n3584 = 1'b0;
      5'b01000: n3584 = 1'b0;
      5'b00100: n3584 = 1'b1;
      5'b00010: n3584 = 1'b1;
      5'b00001: n3584 = 1'b0;
      default: n3584 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3587 = intcycle ? 3'b101 : 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3588 = intcycle ? n3559 : n2482;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3590 = intcycle ? n3562 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3592 = intcycle ? n3566 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3594 = intcycle ? n3570 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3596 = intcycle ? n3574 : 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3598 = intcycle ? n3577 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3600 = intcycle ? n3580 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:861:25 */
  assign n3602 = intcycle ? n3584 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3604 = nmicycle ? 3'b011 : n3587;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3605 = nmicycle ? n3529 : n3588;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3607 = nmicycle ? 1'b0 : n3590;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3608 = nmicycle ? n3533 : n3592;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3609 = nmicycle ? n3537 : n3594;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3610 = nmicycle ? n3541 : n3596;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3612 = nmicycle ? 1'b0 : n3598;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3614 = nmicycle ? 1'b0 : n3600;
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n3615 = nmicycle ? n3545 : n3602;
  /*# upstream/rtl/T80/T80_MCode.vhd:842:17 */
  assign n3617 = ir == 8'b00000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:910:17 */
  assign n3619 = ir == 8'b01110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:913:17 */
  assign n3621 = ir == 8'b11110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:916:17 */
  assign n3623 = ir == 8'b11111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:959:38 */
  assign n3624 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:960:33 */
  assign n3626 = n3624 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:968:68 */
  assign n3628 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:968:46 */
  assign n3629 = {29'b0, n3628};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:970:78 */
  assign n3630 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:969:41 */
  assign n3633 = n3629 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:969:47 */
  assign n3635 = n3629 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:969:47 */
  assign n3636 = n3633 | n3635;
  /*# upstream/rtl/T80/T80_MCode.vhd:969:49 */
  assign n3638 = n3629 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:969:49 */
  assign n3639 = n3636 | n3638;
  /*# upstream/rtl/T80/T80_MCode.vhd:968:41 */
  always @*
    case (n3639)
      1'b1: n3641 = 1'b1;
      default: n3641 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:968:41 */
  always @*
    case (n3639)
      1'b1: n3643 = n3630;
      default: n3643 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:968:41 */
  always @*
    case (n3639)
      1'b1: n3646 = 1'b0;
      default: n3646 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:962:33 */
  assign n3648 = n3624 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:985:68 */
  assign n3650 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:985:46 */
  assign n3651 = {29'b0, n3650};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:987:78 */
  assign n3652 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:986:41 */
  assign n3654 = n3651 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:986:47 */
  assign n3656 = n3651 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:986:47 */
  assign n3657 = n3654 | n3656;
  /*# upstream/rtl/T80/T80_MCode.vhd:986:49 */
  assign n3659 = n3651 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:986:49 */
  assign n3660 = n3657 | n3659;
  /*# upstream/rtl/T80/T80_MCode.vhd:985:41 */
  always @*
    case (n3660)
      1'b1: n3663 = 1'b0;
      default: n3663 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:985:41 */
  always @*
    case (n3660)
      1'b1: n3665 = n3652;
      default: n3665 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:985:41 */
  always @*
    case (n3660)
      1'b1: n3668 = 1'b0;
      default: n3668 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:979:33 */
  assign n3670 = n3624 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  assign n3671 = {n3670, n3648, n3626};
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3673 = n2482;
      3'b010: n3673 = 3'b100;
      3'b001: n3673 = n2482;
      default: n3673 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3677 = 1'b1;
      3'b010: n3677 = 1'b1;
      3'b001: n3677 = 1'b0;
      default: n3677 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3679 = 3'b100;
      3'b010: n3679 = 3'b101;
      3'b001: n3679 = 3'b000;
      default: n3679 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3681 = n3663;
      3'b010: n3681 = n3641;
      3'b001: n3681 = 1'b0;
      default: n3681 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3683 = n3665;
      3'b010: n3683 = n3643;
      3'b001: n3683 = 2'b00;
      default: n3683 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3685 = n3668;
      3'b010: n3685 = n3646;
      3'b001: n3685 = 1'b0;
      default: n3685 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3688 = 4'b0001;
      3'b010: n3688 = 4'b0000;
      3'b001: n3688 = n2485;
      default: n3688 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3692 = 1'b1;
      3'b010: n3692 = 1'b1;
      3'b001: n3692 = 1'b0;
      default: n3692 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3696 = 1'b1;
      3'b010: n3696 = 1'b1;
      3'b001: n3696 = 1'b0;
      default: n3696 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3699 = 2'b00;
      3'b010: n3699 = 2'b11;
      3'b001: n3699 = 2'b00;
      default: n3699 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3703 = 1'b1;
      3'b010: n3703 = 1'b1;
      3'b001: n3703 = 1'b0;
      default: n3703 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:959:33 */
  always @*
    case (n3671)
      3'b100: n3707 = 1'b0;
      3'b010: n3707 = 1'b1;
      3'b001: n3707 = 1'b1;
      default: n3707 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:921:17 */
  assign n3709 = ir == 8'b00001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:32 */
  assign n3711 = ir == 8'b00011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:32 */
  assign n3712 = n3709 | n3711;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:43 */
  assign n3714 = ir == 8'b00101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:43 */
  assign n3715 = n3712 | n3714;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:54 */
  assign n3717 = ir == 8'b00111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:921:54 */
  assign n3718 = n3715 | n3717;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:17 */
  assign n3721 = ir == 8'b00000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:32 */
  assign n3723 = ir == 8'b00010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:32 */
  assign n3724 = n3721 | n3723;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:43 */
  assign n3726 = ir == 8'b00100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:43 */
  assign n3727 = n3724 | n3726;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:54 */
  assign n3729 = ir == 8'b00110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:995:54 */
  assign n3730 = n3727 | n3729;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:17 */
  assign n3733 = ir == 8'b00001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:32 */
  assign n3735 = ir == 8'b00011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:32 */
  assign n3736 = n3733 | n3735;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:43 */
  assign n3738 = ir == 8'b00101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:43 */
  assign n3739 = n3736 | n3738;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:54 */
  assign n3741 = ir == 8'b00111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1010:54 */
  assign n3742 = n3739 | n3741;
  /*# upstream/rtl/T80/T80_MCode.vhd:1027:17 */
  assign n3745 = ir == 8'b00000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1029:25 */
  assign n3747 = ir == 8'b00010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1029:25 */
  assign n3748 = n3745 | n3747;
  /*# upstream/rtl/T80/T80_MCode.vhd:1031:25 */
  assign n3750 = ir == 8'b00001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1031:25 */
  assign n3751 = n3748 | n3750;
  /*# upstream/rtl/T80/T80_MCode.vhd:1033:25 */
  assign n3753 = ir == 8'b00011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1033:25 */
  assign n3754 = n3751 | n3753;
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:30 */
  assign n3755 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1050:25 */
  assign n3757 = n3755 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1053:25 */
  assign n3759 = n3755 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:25 */
  assign n3760 = {n3759, n3757};
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:25 */
  always @*
    case (n3760)
      2'b10: n3764 = 1'b1;
      2'b01: n3764 = 1'b1;
      default: n3764 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:25 */
  always @*
    case (n3760)
      2'b10: n3767 = 1'b1;
      2'b01: n3767 = 1'b0;
      default: n3767 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:25 */
  always @*
    case (n3760)
      2'b10: n3770 = 1'b0;
      2'b01: n3770 = 1'b1;
      default: n3770 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1049:25 */
  always @*
    case (n3760)
      2'b10: n3773 = 1'b1;
      2'b01: n3773 = 1'b0;
      default: n3773 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1042:17 */
  assign n3775 = ir == 8'b11000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:38 */
  assign n3777 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1125:33 */
  assign n3779 = n3777 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1133:73 */
  assign n3781 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:47 */
  assign n3786 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:56 */
  assign n3787 = ~n3786;
  /*# upstream/rtl/T80/T80_MCode.vhd:180:25 */
  assign n3789 = n3781 == 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:181:47 */
  assign n3790 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:181:25 */
  assign n3792 = n3781 == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:47 */
  assign n3793 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:182:56 */
  assign n3794 = ~n3793;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:25 */
  assign n3796 = n3781 == 3'b010;
  /*# upstream/rtl/T80/T80_MCode.vhd:183:47 */
  assign n3797 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:183:25 */
  assign n3799 = n3781 == 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:47 */
  assign n3800 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:184:56 */
  assign n3801 = ~n3800;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:25 */
  assign n3803 = n3781 == 3'b100;
  /*# upstream/rtl/T80/T80_MCode.vhd:185:47 */
  assign n3804 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:185:25 */
  assign n3806 = n3781 == 3'b101;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:47 */
  assign n3807 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:186:56 */
  assign n3808 = ~n3807;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:25 */
  assign n3810 = n3781 == 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:187:47 */
  assign n3811 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:187:25 */
  assign n3813 = n3781 == 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  assign n3814 = {n3813, n3810, n3806, n3803, n3799, n3796, n3792, n3789};
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  always @*
    case (n3814)
      8'b10000000: n3816 = n3811;
      8'b01000000: n3816 = n3808;
      8'b00100000: n3816 = n3804;
      8'b00010000: n3816 = n3801;
      8'b00001000: n3816 = n3797;
      8'b00000100: n3816 = n3794;
      8'b00000010: n3816 = n3790;
      8'b00000001: n3816 = n3787;
      default: n3816 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1133:41 */
  assign n3819 = n3816 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1128:33 */
  assign n3821 = n3777 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:33 */
  assign n3822 = {n3821, n3779};
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:33 */
  always @*
    case (n3822)
      2'b10: n3826 = 1'b1;
      2'b01: n3826 = 1'b1;
      default: n3826 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:33 */
  always @*
    case (n3822)
      2'b10: n3828 = n3819;
      2'b01: n3828 = 1'b0;
      default: n3828 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:33 */
  always @*
    case (n3822)
      2'b10: n3831 = 1'b0;
      2'b01: n3831 = 1'b1;
      default: n3831 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1124:33 */
  always @*
    case (n3822)
      2'b10: n3834 = 1'b1;
      2'b01: n3834 = 1'b0;
      default: n3834 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:17 */
  assign n3836 = ir == 8'b11000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:32 */
  assign n3838 = ir == 8'b11001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:32 */
  assign n3839 = n3836 | n3838;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:43 */
  assign n3841 = ir == 8'b11010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:43 */
  assign n3842 = n3839 | n3841;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:54 */
  assign n3844 = ir == 8'b11011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:54 */
  assign n3845 = n3842 | n3844;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:65 */
  assign n3847 = ir == 8'b11100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:65 */
  assign n3848 = n3845 | n3847;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:76 */
  assign n3850 = ir == 8'b11101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:76 */
  assign n3851 = n3848 | n3850;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:87 */
  assign n3853 = ir == 8'b11110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:87 */
  assign n3854 = n3851 | n3853;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:98 */
  assign n3856 = ir == 8'b11111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1061:98 */
  assign n3857 = n3854 | n3856;
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:38 */
  assign n3858 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1146:33 */
  assign n3860 = n3858 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1149:33 */
  assign n3862 = n3858 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  assign n3863 = {n3862, n3860};
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  always @*
    case (n3863)
      2'b10: n3865 = 3'b101;
      2'b01: n3865 = n2482;
      default: n3865 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  always @*
    case (n3863)
      2'b10: n3868 = 1'b0;
      2'b01: n3868 = 1'b1;
      default: n3868 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  always @*
    case (n3863)
      2'b10: n3871 = 1'b1;
      2'b01: n3871 = 1'b0;
      default: n3871 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  always @*
    case (n3863)
      2'b10: n3874 = 1'b1;
      2'b01: n3874 = 1'b0;
      default: n3874 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1145:33 */
  always @*
    case (n3863)
      2'b10: n3877 = 1'b0;
      2'b01: n3877 = 1'b1;
      default: n3877 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1141:17 */
  assign n3879 = ir == 8'b00011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:38 */
  assign n3880 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1163:45 */
  assign n3881 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1163:54 */
  assign n3882 = ~n3881;
  /*# upstream/rtl/T80/T80_MCode.vhd:1163:41 */
  assign n3885 = n3882 ? 3'b010 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1163:41 */
  assign n3888 = n3882 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1161:33 */
  assign n3890 = n3880 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1168:33 */
  assign n3892 = n3880 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  assign n3893 = {n3892, n3890};
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3895 = 3'b011;
      2'b01: n3895 = n3885;
      default: n3895 = 3'b011;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3898 = 3'b101;
      2'b01: n3898 = n2482;
      default: n3898 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3901 = 1'b0;
      2'b01: n3901 = 1'b1;
      default: n3901 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3904 = 1'b1;
      2'b01: n3904 = 1'b0;
      default: n3904 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3907 = 1'b1;
      2'b01: n3907 = 1'b0;
      default: n3907 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1160:33 */
  always @*
    case (n3893)
      2'b10: n3909 = 1'b0;
      2'b01: n3909 = n3888;
      default: n3909 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1156:17 */
  assign n3911 = ir == 8'b00111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:38 */
  assign n3912 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1182:45 */
  assign n3913 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1182:41 */
  assign n3916 = n3913 ? 3'b010 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1182:41 */
  assign n3919 = n3913 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1180:33 */
  assign n3921 = n3912 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1187:33 */
  assign n3923 = n3912 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  assign n3924 = {n3923, n3921};
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3926 = 3'b011;
      2'b01: n3926 = n3916;
      default: n3926 = 3'b011;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3929 = 3'b101;
      2'b01: n3929 = n2482;
      default: n3929 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3932 = 1'b0;
      2'b01: n3932 = 1'b1;
      default: n3932 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3935 = 1'b1;
      2'b01: n3935 = 1'b0;
      default: n3935 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3938 = 1'b1;
      2'b01: n3938 = 1'b0;
      default: n3938 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1179:33 */
  always @*
    case (n3924)
      2'b10: n3940 = 1'b0;
      2'b01: n3940 = n3919;
      default: n3940 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1175:17 */
  assign n3942 = ir == 8'b00110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:38 */
  assign n3943 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1201:45 */
  assign n3944 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1201:54 */
  assign n3945 = ~n3944;
  /*# upstream/rtl/T80/T80_MCode.vhd:1201:41 */
  assign n3948 = n3945 ? 3'b010 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1201:41 */
  assign n3951 = n3945 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1199:33 */
  assign n3953 = n3943 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1206:33 */
  assign n3955 = n3943 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  assign n3956 = {n3955, n3953};
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3958 = 3'b011;
      2'b01: n3958 = n3948;
      default: n3958 = 3'b011;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3961 = 3'b101;
      2'b01: n3961 = n2482;
      default: n3961 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3964 = 1'b0;
      2'b01: n3964 = 1'b1;
      default: n3964 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3967 = 1'b1;
      2'b01: n3967 = 1'b0;
      default: n3967 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3970 = 1'b1;
      2'b01: n3970 = 1'b0;
      default: n3970 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1198:33 */
  always @*
    case (n3956)
      2'b10: n3972 = 1'b0;
      2'b01: n3972 = n3951;
      default: n3972 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1194:17 */
  assign n3974 = ir == 8'b00101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:38 */
  assign n3975 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1220:45 */
  assign n3976 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1220:41 */
  assign n3979 = n3976 ? 3'b010 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1220:41 */
  assign n3982 = n3976 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1218:33 */
  assign n3984 = n3975 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1225:33 */
  assign n3986 = n3975 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  assign n3987 = {n3986, n3984};
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n3989 = 3'b011;
      2'b01: n3989 = n3979;
      default: n3989 = 3'b011;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n3992 = 3'b101;
      2'b01: n3992 = n2482;
      default: n3992 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n3995 = 1'b0;
      2'b01: n3995 = 1'b1;
      default: n3995 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n3998 = 1'b1;
      2'b01: n3998 = 1'b0;
      default: n3998 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n4001 = 1'b1;
      2'b01: n4001 = 1'b0;
      default: n4001 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1217:33 */
  always @*
    case (n3987)
      2'b10: n4003 = 1'b0;
      2'b01: n4003 = n3982;
      default: n4003 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1213:17 */
  assign n4005 = ir == 8'b00100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1232:17 */
  assign n4007 = ir == 8'b11101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:38 */
  assign n4008 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1248:33 */
  assign n4011 = n4008 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1256:33 */
  assign n4013 = n4008 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1260:33 */
  assign n4015 = n4008 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  assign n4016 = {n4015, n4013, n4011};
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4019 = 3'b101;
      3'b010: n4019 = n2482;
      3'b001: n4019 = 3'b101;
      default: n4019 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4022 = 1'b0;
      3'b010: n4022 = 1'b1;
      3'b001: n4022 = 1'b0;
      default: n4022 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4025 = 1'b0;
      3'b010: n4025 = 1'b0;
      3'b001: n4025 = 1'b1;
      default: n4025 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4027 = 3'b000;
      3'b010: n4027 = 3'b000;
      3'b001: n4027 = 3'b000;
      default: n4027 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4030 = 4'b0000;
      3'b010: n4030 = 4'b0000;
      3'b001: n4030 = 4'b1010;
      default: n4030 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4032 = n2485;
      3'b010: n4032 = n2485;
      3'b001: n4032 = 4'b0010;
      default: n4032 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4035 = 1'b0;
      3'b010: n4035 = 1'b0;
      3'b001: n4035 = 1'b1;
      default: n4035 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4038 = 1'b1;
      3'b010: n4038 = 1'b0;
      3'b001: n4038 = 1'b0;
      default: n4038 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4042 = 1'b0;
      3'b010: n4042 = 1'b1;
      3'b001: n4042 = 1'b1;
      default: n4042 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4045 = 1'b1;
      3'b010: n4045 = 1'b0;
      3'b001: n4045 = 1'b0;
      default: n4045 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  always @*
    case (n4016)
      3'b100: n4048 = 1'b0;
      3'b010: n4048 = 1'b1;
      3'b001: n4048 = 1'b0;
      default: n4048 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1235:17 */
  assign n4050 = ir == 8'b00010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:30 */
  assign n4051 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1277:25 */
  assign n4053 = n4051 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1280:25 */
  assign n4055 = n4051 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1287:25 */
  assign n4057 = n4051 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1292:25 */
  assign n4059 = n4051 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4060 = {n4059, n4057, n4055, n4053};
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4062 = n2482;
      4'b0100: n4062 = n2482;
      4'b0010: n4062 = 3'b100;
      4'b0001: n4062 = n2482;
      default: n4062 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4066 = 1'b0;
      4'b0100: n4066 = 1'b0;
      4'b0010: n4066 = 1'b1;
      4'b0001: n4066 = 1'b1;
      default: n4066 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4070 = 4'b0000;
      4'b0100: n4070 = 4'b1111;
      4'b0010: n4070 = 4'b1111;
      4'b0001: n4070 = 4'b0000;
      default: n4070 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4074 = 4'b0000;
      4'b0100: n4074 = 4'b1100;
      4'b0010: n4074 = 4'b1101;
      4'b0001: n4074 = 4'b0000;
      default: n4074 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4078 = 3'b111;
      4'b0100: n4078 = 3'b101;
      4'b0010: n4078 = 3'b101;
      4'b0001: n4078 = 3'b111;
      default: n4078 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4081 = 1'b1;
      4'b0100: n4081 = 1'b0;
      4'b0010: n4081 = 1'b0;
      4'b0001: n4081 = 1'b0;
      default: n4081 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4084 = 1'b0;
      4'b0100: n4084 = 1'b0;
      4'b0010: n4084 = 1'b0;
      4'b0001: n4084 = 1'b1;
      default: n4084 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4087 = 1'b0;
      4'b0100: n4087 = 1'b0;
      4'b0010: n4087 = 1'b1;
      4'b0001: n4087 = 1'b0;
      default: n4087 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  always @*
    case (n4060)
      4'b1000: n4091 = 1'b1;
      4'b0100: n4091 = 1'b1;
      4'b0010: n4091 = 1'b0;
      4'b0001: n4091 = 1'b0;
      default: n4091 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1269:17 */
  assign n4093 = ir == 8'b11001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:38 */
  assign n4096 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1306:33 */
  assign n4098 = n4096 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:73 */
  assign n4100 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:47 */
  assign n4105 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:56 */
  assign n4106 = ~n4105;
  /*# upstream/rtl/T80/T80_MCode.vhd:180:25 */
  assign n4108 = n4100 == 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:181:47 */
  assign n4109 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:181:25 */
  assign n4111 = n4100 == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:47 */
  assign n4112 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:182:56 */
  assign n4113 = ~n4112;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:25 */
  assign n4115 = n4100 == 3'b010;
  /*# upstream/rtl/T80/T80_MCode.vhd:183:47 */
  assign n4116 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:183:25 */
  assign n4118 = n4100 == 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:47 */
  assign n4119 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:184:56 */
  assign n4120 = ~n4119;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:25 */
  assign n4122 = n4100 == 3'b100;
  /*# upstream/rtl/T80/T80_MCode.vhd:185:47 */
  assign n4123 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:185:25 */
  assign n4125 = n4100 == 3'b101;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:47 */
  assign n4126 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:186:56 */
  assign n4127 = ~n4126;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:25 */
  assign n4129 = n4100 == 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:187:47 */
  assign n4130 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:187:25 */
  assign n4132 = n4100 == 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  assign n4133 = {n4132, n4129, n4125, n4122, n4118, n4115, n4111, n4108};
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  always @*
    case (n4133)
      8'b10000000: n4135 = n4130;
      8'b01000000: n4135 = n4127;
      8'b00100000: n4135 = n4123;
      8'b00010000: n4135 = n4120;
      8'b00001000: n4135 = n4116;
      8'b00000100: n4135 = n4113;
      8'b00000010: n4135 = n4109;
      8'b00000001: n4135 = n4106;
      default: n4135 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:41 */
  assign n4138 = n4135 ? 3'b101 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:41 */
  assign n4140 = n4135 ? 3'b100 : n2482;
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:41 */
  assign n4143 = n4135 ? 4'b1111 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:41 */
  assign n4146 = n4135 ? 4'b1101 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1312:41 */
  assign n4149 = n4135 ? 3'b101 : 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1309:33 */
  assign n4151 = n4096 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1320:33 */
  assign n4153 = n4096 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1325:33 */
  assign n4155 = n4096 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4156 = {n4155, n4153, n4151, n4098};
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4158 = 3'b101;
      4'b0100: n4158 = 3'b101;
      4'b0010: n4158 = n4138;
      4'b0001: n4158 = 3'b101;
      default: n4158 = 3'b101;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4160 = n2482;
      4'b0100: n4160 = n2482;
      4'b0010: n4160 = n4140;
      4'b0001: n4160 = n2482;
      default: n4160 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4164 = 1'b0;
      4'b0100: n4164 = 1'b0;
      4'b0010: n4164 = 1'b1;
      4'b0001: n4164 = 1'b1;
      default: n4164 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4167 = 4'b0000;
      4'b0100: n4167 = 4'b1111;
      4'b0010: n4167 = n4143;
      4'b0001: n4167 = 4'b0000;
      default: n4167 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4170 = 4'b0000;
      4'b0100: n4170 = 4'b1100;
      4'b0010: n4170 = n4146;
      4'b0001: n4170 = 4'b0000;
      default: n4170 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4173 = 3'b111;
      4'b0100: n4173 = 3'b101;
      4'b0010: n4173 = n4149;
      4'b0001: n4173 = 3'b111;
      default: n4173 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4176 = 1'b1;
      4'b0100: n4176 = 1'b0;
      4'b0010: n4176 = 1'b0;
      4'b0001: n4176 = 1'b0;
      default: n4176 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4179 = 1'b0;
      4'b0100: n4179 = 1'b0;
      4'b0010: n4179 = 1'b0;
      4'b0001: n4179 = 1'b1;
      default: n4179 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4182 = 1'b0;
      4'b0100: n4182 = 1'b0;
      4'b0010: n4182 = 1'b1;
      4'b0001: n4182 = 1'b0;
      default: n4182 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  always @*
    case (n4156)
      4'b1000: n4186 = 1'b1;
      4'b0100: n4186 = 1'b1;
      4'b0010: n4186 = 1'b0;
      4'b0001: n4186 = 1'b0;
      default: n4186 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:17 */
  assign n4188 = ir == 8'b11000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:32 */
  assign n4190 = ir == 8'b11001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:32 */
  assign n4191 = n4188 | n4190;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:43 */
  assign n4193 = ir == 8'b11010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:43 */
  assign n4194 = n4191 | n4193;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:54 */
  assign n4196 = ir == 8'b11011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:54 */
  assign n4197 = n4194 | n4196;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:65 */
  assign n4199 = ir == 8'b11100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:65 */
  assign n4200 = n4197 | n4199;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:76 */
  assign n4202 = ir == 8'b11101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:76 */
  assign n4203 = n4200 | n4202;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:87 */
  assign n4205 = ir == 8'b11110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:87 */
  assign n4206 = n4203 | n4205;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:98 */
  assign n4208 = ir == 8'b11111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1297:98 */
  assign n4209 = n4206 | n4208;
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:38 */
  assign n4210 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1350:33 */
  assign n4212 = n4210 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1353:33 */
  assign n4214 = n4210 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1357:33 */
  assign n4216 = n4210 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  assign n4217 = {n4216, n4214, n4212};
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  always @*
    case (n4217)
      3'b100: n4221 = 4'b0111;
      3'b010: n4221 = 4'b0111;
      3'b001: n4221 = 4'b0000;
      default: n4221 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  always @*
    case (n4217)
      3'b100: n4225 = 3'b111;
      3'b010: n4225 = 3'b101;
      3'b001: n4225 = 3'b101;
      default: n4225 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  always @*
    case (n4217)
      3'b100: n4228 = 1'b1;
      3'b010: n4228 = 1'b0;
      3'b001: n4228 = 1'b0;
      default: n4228 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  always @*
    case (n4217)
      3'b100: n4231 = 1'b0;
      3'b010: n4231 = 1'b1;
      3'b001: n4231 = 1'b0;
      default: n4231 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1331:17 */
  assign n4233 = ir == 8'b11001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:46 */
  assign n4235 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1437:81 */
  assign n4237 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:47 */
  assign n4242 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:180:56 */
  assign n4243 = ~n4242;
  /*# upstream/rtl/T80/T80_MCode.vhd:180:25 */
  assign n4245 = n4237 == 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:181:47 */
  assign n4246 = f[6]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:181:25 */
  assign n4248 = n4237 == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:47 */
  assign n4249 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:182:56 */
  assign n4250 = ~n4249;
  /*# upstream/rtl/T80/T80_MCode.vhd:182:25 */
  assign n4252 = n4237 == 3'b010;
  /*# upstream/rtl/T80/T80_MCode.vhd:183:47 */
  assign n4253 = f[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:183:25 */
  assign n4255 = n4237 == 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:47 */
  assign n4256 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:184:56 */
  assign n4257 = ~n4256;
  /*# upstream/rtl/T80/T80_MCode.vhd:184:25 */
  assign n4259 = n4237 == 3'b100;
  /*# upstream/rtl/T80/T80_MCode.vhd:185:47 */
  assign n4260 = f[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:185:25 */
  assign n4262 = n4237 == 3'b101;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:47 */
  assign n4263 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:186:56 */
  assign n4264 = ~n4263;
  /*# upstream/rtl/T80/T80_MCode.vhd:186:25 */
  assign n4266 = n4237 == 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:187:47 */
  assign n4267 = f[7]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:187:25 */
  assign n4269 = n4237 == 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  assign n4270 = {n4269, n4266, n4262, n4259, n4255, n4252, n4248, n4245};
  /*# upstream/rtl/T80/T80_MCode.vhd:179:25 */
  always @*
    case (n4270)
      8'b10000000: n4272 = n4267;
      8'b01000000: n4272 = n4264;
      8'b00100000: n4272 = n4260;
      8'b00010000: n4272 = n4257;
      8'b00001000: n4272 = n4253;
      8'b00000100: n4272 = n4250;
      8'b00000010: n4272 = n4246;
      8'b00000001: n4272 = n4243;
      default: n4272 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1437:49 */
  assign n4275 = n4272 ? 3'b011 : 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1437:49 */
  assign n4278 = n4272 ? 3'b101 : 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1436:41 */
  assign n4280 = n4235 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1443:41 */
  assign n4282 = n4235 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1447:41 */
  assign n4284 = n4235 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  assign n4285 = {n4284, n4282, n4280};
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4287 = 3'b011;
      3'b010: n4287 = 3'b011;
      3'b001: n4287 = n4275;
      default: n4287 = 3'b011;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4290 = n2482;
      3'b010: n4290 = n2482;
      3'b001: n4290 = 3'b101;
      default: n4290 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4294 = 4'b0111;
      3'b010: n4294 = 4'b0111;
      3'b001: n4294 = 4'b0000;
      default: n4294 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4297 = 3'b111;
      3'b010: n4297 = 3'b101;
      3'b001: n4297 = n4278;
      default: n4297 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4300 = 1'b1;
      3'b010: n4300 = 1'b0;
      3'b001: n4300 = 1'b0;
      default: n4300 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  always @*
    case (n4285)
      3'b100: n4303 = 1'b0;
      3'b010: n4303 = 1'b1;
      3'b001: n4303 = 1'b0;
      default: n4303 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:17 */
  assign n4305 = ir == 8'b11000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:32 */
  assign n4307 = ir == 8'b11001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:32 */
  assign n4308 = n4305 | n4307;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:43 */
  assign n4310 = ir == 8'b11010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:43 */
  assign n4311 = n4308 | n4310;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:54 */
  assign n4313 = ir == 8'b11011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:54 */
  assign n4314 = n4311 | n4313;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:65 */
  assign n4316 = ir == 8'b11100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:65 */
  assign n4317 = n4314 | n4316;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:76 */
  assign n4319 = ir == 8'b11101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:76 */
  assign n4320 = n4317 | n4319;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:87 */
  assign n4322 = ir == 8'b11110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:87 */
  assign n4323 = n4320 | n4322;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:98 */
  assign n4325 = ir == 8'b11111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1363:98 */
  assign n4326 = n4323 | n4325;
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:38 */
  assign n4327 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1477:33 */
  assign n4329 = n4327 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1482:33 */
  assign n4331 = n4327 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1487:33 */
  assign n4333 = n4327 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4334 = {n4333, n4331, n4329};
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4336 = n2482;
      3'b010: n4336 = n2482;
      3'b001: n4336 = 3'b101;
      default: n4336 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4340 = 4'b0000;
      3'b010: n4340 = 4'b1111;
      3'b001: n4340 = 4'b1111;
      default: n4340 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4344 = 4'b0000;
      3'b010: n4344 = 4'b1100;
      3'b001: n4344 = 4'b1101;
      default: n4344 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4348 = 3'b111;
      3'b010: n4348 = 3'b101;
      3'b001: n4348 = 3'b101;
      default: n4348 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4351 = 1'b1;
      3'b010: n4351 = 1'b0;
      3'b001: n4351 = 1'b0;
      default: n4351 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  always @*
    case (n4334)
      3'b100: n4355 = 1'b1;
      3'b010: n4355 = 1'b1;
      3'b001: n4355 = 1'b0;
      default: n4355 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:17 */
  assign n4357 = ir == 8'b11000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:32 */
  assign n4359 = ir == 8'b11001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:32 */
  assign n4360 = n4357 | n4359;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:43 */
  assign n4362 = ir == 8'b11010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:43 */
  assign n4363 = n4360 | n4362;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:54 */
  assign n4365 = ir == 8'b11011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:54 */
  assign n4366 = n4363 | n4365;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:65 */
  assign n4368 = ir == 8'b11100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:65 */
  assign n4369 = n4366 | n4368;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:76 */
  assign n4371 = ir == 8'b11101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:76 */
  assign n4372 = n4369 | n4371;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:87 */
  assign n4374 = ir == 8'b11110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:87 */
  assign n4375 = n4372 | n4374;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:98 */
  assign n4377 = ir == 8'b11111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1454:98 */
  assign n4378 = n4375 | n4377;
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:38 */
  assign n4379 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1500:33 */
  assign n4381 = n4379 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1503:33 */
  assign n4383 = n4379 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:33 */
  assign n4384 = {n4383, n4381};
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:33 */
  always @*
    case (n4384)
      2'b10: n4387 = 1'b0;
      2'b01: n4387 = 1'b1;
      default: n4387 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:33 */
  always @*
    case (n4384)
      2'b10: n4390 = 1'b1;
      2'b01: n4390 = 1'b0;
      default: n4390 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:33 */
  always @*
    case (n4384)
      2'b10: n4393 = 3'b111;
      2'b01: n4393 = 3'b100;
      default: n4393 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1499:33 */
  always @*
    case (n4384)
      2'b10: n4396 = 1'b1;
      2'b01: n4396 = 1'b0;
      default: n4396 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1495:17 */
  assign n4398 = ir == 8'b11011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:38 */
  assign n4399 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1514:33 */
  assign n4401 = n4399 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1518:33 */
  assign n4403 = n4399 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  assign n4404 = {n4403, n4401};
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  always @*
    case (n4404)
      2'b10: n4407 = 1'b0;
      2'b01: n4407 = 1'b1;
      default: n4407 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  always @*
    case (n4404)
      2'b10: n4410 = 4'b0000;
      2'b01: n4410 = 4'b0111;
      default: n4410 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  always @*
    case (n4404)
      2'b10: n4413 = 3'b111;
      2'b01: n4413 = 3'b100;
      default: n4413 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  always @*
    case (n4404)
      2'b10: n4416 = 1'b1;
      2'b01: n4416 = 1'b0;
      default: n4416 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  always @*
    case (n4404)
      2'b10: n4419 = 1'b1;
      2'b01: n4419 = 1'b0;
      default: n4419 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1509:17 */
  assign n4421 = ir == 8'b11010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1531:17 */
  assign n4423 = ir == 8'b11001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1536:17 */
  assign n4425 = ir == 8'b11101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1541:17 */
  assign n4427 = ir == 8'b11011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1541:32 */
  assign n4429 = ir == 8'b11111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1541:32 */
  assign n4430 = n4427 | n4429;
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  assign n4431 = {n4430, n4425, n4423, n4421, n4398, n4378, n4326, n4233, n4209, n4093, n4050, n4007, n4005, n3974, n3942, n3911, n3879, n3857, n3775, n3754, n3742, n3730, n3718, n3623, n3621, n3619, n3617, n3519, n3517, n3515, n3513, n3510, n3475, n3455, n3420, n3400, n3361, n3318, n3150, n3106, n3104, n3102, n3100, n3047, n2998, n2996, n2959, n2922, n2875, n2846, n2826, n2806, n2783, n2769, n2755, n2733, n2696, n2662, n2631};
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4464 = 3'b001;
      59'b01000000000000000000000000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00100000000000000000000000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00010000000000000000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00001000000000000000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000100000000000000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000010000000000000000000000000000000000000000000000000000: n4464 = n4287;
      59'b00000001000000000000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000100000000000000000000000000000000000000000000000000: n4464 = n4158;
      59'b00000000010000000000000000000000000000000000000000000000000: n4464 = 3'b101;
      59'b00000000001000000000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000100000000000000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000010000000000000000000000000000000000000000000000: n4464 = n3989;
      59'b00000000000001000000000000000000000000000000000000000000000: n4464 = n3958;
      59'b00000000000000100000000000000000000000000000000000000000000: n4464 = n3926;
      59'b00000000000000010000000000000000000000000000000000000000000: n4464 = n3895;
      59'b00000000000000001000000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000100000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000010000000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000001000000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000100000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000010000000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000001000000000000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000000000100000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000010000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000001000000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000100000000000000000000000000000000: n4464 = n3604;
      59'b00000000000000000000000000010000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000001000000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000100000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000010000000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000001000000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000000000000000000100000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000010000000000000000000000000: n4464 = 3'b011;
      59'b00000000000000000000000000000000001000000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000100000000000000000000000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000010000000000000000000000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000001000000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000000100000000000000000000: n4464 = 3'b101;
      59'b00000000000000000000000000000000000000010000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000000001000000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000000000100000000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000000000010000000000000000: n4464 = 3'b011;
      59'b00000000000000000000000000000000000000000001000000000000000: n4464 = 3'b011;
      59'b00000000000000000000000000000000000000000000100000000000000: n4464 = 3'b001;
      59'b00000000000000000000000000000000000000000000010000000000000: n4464 = 3'b101;
      59'b00000000000000000000000000000000000000000000001000000000000: n4464 = 3'b101;
      59'b00000000000000000000000000000000000000000000000100000000000: n4464 = 3'b011;
      59'b00000000000000000000000000000000000000000000000010000000000: n4464 = 3'b100;
      59'b00000000000000000000000000000000000000000000000001000000000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000100000000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000010000000: n4464 = 3'b100;
      59'b00000000000000000000000000000000000000000000000000001000000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000000100000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000000010000: n4464 = 3'b011;
      59'b00000000000000000000000000000000000000000000000000000001000: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000000000100: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000000000010: n4464 = 3'b010;
      59'b00000000000000000000000000000000000000000000000000000000001: n4464 = 3'b001;
      default: n4464 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b01000000000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00100000000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00010000000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00001000000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000100000000000000000000000000000000000000000000000000000: n4469 = n4336;
      59'b00000010000000000000000000000000000000000000000000000000000: n4469 = n4290;
      59'b00000001000000000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000000100000000000000000000000000000000000000000000000000: n4469 = n4160;
      59'b00000000010000000000000000000000000000000000000000000000000: n4469 = n4062;
      59'b00000000001000000000000000000000000000000000000000000000000: n4469 = n4019;
      59'b00000000000100000000000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000010000000000000000000000000000000000000000000000: n4469 = n3992;
      59'b00000000000001000000000000000000000000000000000000000000000: n4469 = n3961;
      59'b00000000000000100000000000000000000000000000000000000000000: n4469 = n3929;
      59'b00000000000000010000000000000000000000000000000000000000000: n4469 = n3898;
      59'b00000000000000001000000000000000000000000000000000000000000: n4469 = n3865;
      59'b00000000000000000100000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000010000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000001000000000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000100000000000000000000000000000000000000: n4469 = 3'b110;
      59'b00000000000000000000010000000000000000000000000000000000000: n4469 = 3'b110;
      59'b00000000000000000000001000000000000000000000000000000000000: n4469 = n3673;
      59'b00000000000000000000000100000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000010000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000001000000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000100000000000000000000000000000000: n4469 = n3605;
      59'b00000000000000000000000000010000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000001000000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000100000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000010000000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000001000000000000000000000000000: n4469 = n3485;
      59'b00000000000000000000000000000000100000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000010000000000000000000000000: n4469 = n3430;
      59'b00000000000000000000000000000000001000000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000100000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000010000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000001000000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000100000000000000000000: n4469 = n3121;
      59'b00000000000000000000000000000000000000010000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000001000000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000100000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000010000000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000001000000000000000: n4469 = n3022;
      59'b00000000000000000000000000000000000000000000100000000000000: n4469 = 3'b110;
      59'b00000000000000000000000000000000000000000000010000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000001000000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000100000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000010000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000001000000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000100000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000010000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000001000000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000100000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000010000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000001000: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000000100: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000000010: n4469 = n2482;
      59'b00000000000000000000000000000000000000000000000000000000001: n4469 = n2482;
      default: n4469 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4475 = 2'b11;
      59'b01000000000000000000000000000000000000000000000000000000000: n4475 = 2'b10;
      59'b00100000000000000000000000000000000000000000000000000000000: n4475 = 2'b01;
      59'b00010000000000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00001000000000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000100000000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000010000000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000001000000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000100000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000010000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000001000000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000100000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000010000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000001000000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000100000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000010000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000001000000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000100000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000010000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000001000000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000100000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000010000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000001000000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000100000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000010000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000001000000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000100000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000010000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000001000000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000100000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000010000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000001000000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000100000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000010000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000001000000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000100000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000010000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000001000000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000100000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000010000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000001000000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000100000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000010000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000001000000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000100000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000010000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000001000000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000100000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000010000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000001000000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000100000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000010000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000001000000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000100000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000010000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000001000: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000100: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000010: n4475 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000001: n4475 = 2'b00;
      default: n4475 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4478 = n4407;
      59'b00001000000000000000000000000000000000000000000000000000000: n4478 = n4387;
      59'b00000100000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4478 = n4164;
      59'b00000000010000000000000000000000000000000000000000000000000: n4478 = n4066;
      59'b00000000001000000000000000000000000000000000000000000000000: n4478 = n4022;
      59'b00000000000100000000000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4478 = n3995;
      59'b00000000000001000000000000000000000000000000000000000000000: n4478 = n3964;
      59'b00000000000000100000000000000000000000000000000000000000000: n4478 = n3932;
      59'b00000000000000010000000000000000000000000000000000000000000: n4478 = n3901;
      59'b00000000000000001000000000000000000000000000000000000000000: n4478 = n3868;
      59'b00000000000000000100000000000000000000000000000000000000000: n4478 = n3826;
      59'b00000000000000000010000000000000000000000000000000000000000: n4478 = n3764;
      59'b00000000000000000001000000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4478 = n3607;
      59'b00000000000000000000000000010000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4478 = n3367;
      59'b00000000000000000000000000000000000010000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4478 = n2973;
      59'b00000000000000000000000000000000000000000000001000000000000: n4478 = n2938;
      59'b00000000000000000000000000000000000000000000000100000000000: n4478 = n2903;
      59'b00000000000000000000000000000000000000000000000010000000000: n4478 = n2858;
      59'b00000000000000000000000000000000000000000000000001000000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4478 = n2795;
      59'b00000000000000000000000000000000000000000000000000001000000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4478 = n2743;
      59'b00000000000000000000000000000000000000000000000000000001000: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4478 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4478 = n2637;
      59'b00000000000000000000000000000000000000000000000000000000001: n4478 = 1'b0;
      default: n4478 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4481 = n2976;
      59'b00000000000000000000000000000000000000000000001000000000000: n4481 = n2941;
      59'b00000000000000000000000000000000000000000000000100000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4481 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4481 = 1'b0;
      default: n4481 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n4482 = n3026[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  assign n4483 = n3077[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n4484 = n3125[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n4485 = n3608[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4486 = n4070[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4487 = n4167[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  assign n4488 = n4221[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  assign n4489 = n4294[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4490 = n4340[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b01000000000000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00100000000000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00010000000000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00001000000000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000100000000000000000000000000000000000000000000000000000: n4493 = n4490;
      59'b00000010000000000000000000000000000000000000000000000000000: n4493 = n4489;
      59'b00000001000000000000000000000000000000000000000000000000000: n4493 = n4488;
      59'b00000000100000000000000000000000000000000000000000000000000: n4493 = n4487;
      59'b00000000010000000000000000000000000000000000000000000000000: n4493 = n4486;
      59'b00000000001000000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000100000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000010000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000001000000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000100000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000010000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000001000000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000100000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000010000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000001000000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000100000000000000000000000000000000000000: n4493 = n2477;
      59'b00000000000000000000010000000000000000000000000000000000000: n4493 = n2477;
      59'b00000000000000000000001000000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000100000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000010000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000001000000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000100000000000000000000000000000000: n4493 = n4485;
      59'b00000000000000000000000000010000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000001000000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000100000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000010000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000001000000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000100000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000010000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000001000000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000100000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000010000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000001000000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000100000000000000000000: n4493 = n4484;
      59'b00000000000000000000000000000000000000010000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000001000000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000100000000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000010000000000000000: n4493 = n4483;
      59'b00000000000000000000000000000000000000000001000000000000000: n4493 = n4482;
      59'b00000000000000000000000000000000000000000000100000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000010000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000001000000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000100000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000010000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000001000000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000100000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000010000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000001000000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000100000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000010000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000001000: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000100: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000010: n4493 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000001: n4493 = 2'b00;
      default: n4493 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n4494 = n3026[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:605:25 */
  assign n4495 = n3077[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n4496 = n3125[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n4497 = n3608[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4498 = n4070[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4499 = n4167[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1349:33 */
  assign n4500 = n4221[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1435:41 */
  assign n4501 = n4294[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4502 = n4340[3:2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b01000000000000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00100000000000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00010000000000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00001000000000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000100000000000000000000000000000000000000000000000000000: n4505 = n4502;
      59'b00000010000000000000000000000000000000000000000000000000000: n4505 = n4501;
      59'b00000001000000000000000000000000000000000000000000000000000: n4505 = n4500;
      59'b00000000100000000000000000000000000000000000000000000000000: n4505 = n4499;
      59'b00000000010000000000000000000000000000000000000000000000000: n4505 = n4498;
      59'b00000000001000000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000100000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000010000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000001000000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000100000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000010000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000001000000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000100000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000010000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000001000000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000100000000000000000000000000000000000000: n4505 = 2'b11;
      59'b00000000000000000000010000000000000000000000000000000000000: n4505 = 2'b01;
      59'b00000000000000000000001000000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000100000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000010000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000001000000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000100000000000000000000000000000000: n4505 = n4497;
      59'b00000000000000000000000000010000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000001000000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000100000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000010000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000001000000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000100000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000010000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000001000000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000100000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000010000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000001000000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000100000000000000000000: n4505 = n4496;
      59'b00000000000000000000000000000000000000010000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000001000000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000100000000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000010000000000000000: n4505 = n4495;
      59'b00000000000000000000000000000000000000000001000000000000000: n4505 = n4494;
      59'b00000000000000000000000000000000000000000000100000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000010000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000001000000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000100000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000010000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000001000000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000100000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000010000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000001000000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000100000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000010000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000001000: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000100: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000010: n4505 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000001: n4505 = 2'b00;
      default: n4505 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4514 = n4025;
      59'b00000000000100000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4514 = 1'b1;
      59'b00000000000000000000100000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4514 = n3677;
      59'b00000000000000000000000100000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4514 = 1'b1;
      59'b00000000000000000000000000000001000000000000000000000000000: n4514 = n3488;
      59'b00000000000000000000000000000000100000000000000000000000000: n4514 = 1'b1;
      59'b00000000000000000000000000000000010000000000000000000000000: n4514 = n3433;
      59'b00000000000000000000000000000000001000000000000000000000000: n4514 = 1'b1;
      59'b00000000000000000000000000000000000100000000000000000000000: n4514 = n3370;
      59'b00000000000000000000000000000000000010000000000000000000000: n4514 = n3328;
      59'b00000000000000000000000000000000000001000000000000000000000: n4514 = 1'b1;
      59'b00000000000000000000000000000000000000100000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4514 = n3081;
      59'b00000000000000000000000000000000000000000001000000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4514 = n2945;
      59'b00000000000000000000000000000000000000000000000100000000000: n4514 = n2907;
      59'b00000000000000000000000000000000000000000000000010000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4514 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4514 = n2671;
      59'b00000000000000000000000000000000000000000000000000000000010: n4514 = n2640;
      59'b00000000000000000000000000000000000000000000000000000000001: n4514 = 1'b1;
      default: n4514 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4517 = n4390;
      59'b00000100000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4517 = n2798;
      59'b00000000000000000000000000000000000000000000000000001000000: n4517 = n2778;
      59'b00000000000000000000000000000000000000000000000000000100000: n4517 = n2764;
      59'b00000000000000000000000000000000000000000000000000000010000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4517 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4517 = 1'b0;
      default: n4517 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b01000000000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00100000000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00010000000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00001000000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000100000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000010000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000001000000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000100000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000010000000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000001000000000000000000000000000000000000000000000000: n4520 = n4027;
      59'b00000000000100000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000010000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000001000000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000100000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000010000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000001000000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000100000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000010000000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000001000000000000000000000000000000000000000: n4520 = 3'b111;
      59'b00000000000000000000100000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000010000000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000001000000000000000000000000000000000000: n4520 = n3679;
      59'b00000000000000000000000100000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000010000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000001000000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000100000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000010000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000001000000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000100000000000000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000010000000000000000000000000000: n4520 = 3'b111;
      59'b00000000000000000000000000000001000000000000000000000000000: n4520 = n3490;
      59'b00000000000000000000000000000000100000000000000000000000000: n4520 = n2475;
      59'b00000000000000000000000000000000010000000000000000000000000: n4520 = n3435;
      59'b00000000000000000000000000000000001000000000000000000000000: n4520 = n2475;
      59'b00000000000000000000000000000000000100000000000000000000000: n4520 = n3372;
      59'b00000000000000000000000000000000000010000000000000000000000: n4520 = n3330;
      59'b00000000000000000000000000000000000001000000000000000000000: n4520 = 3'b111;
      59'b00000000000000000000000000000000000000100000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000010000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000001000000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000100000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000010000000000000000: n4520 = n3083;
      59'b00000000000000000000000000000000000000000001000000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000100000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000010000000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000001000000000000: n4520 = n2947;
      59'b00000000000000000000000000000000000000000000000100000000000: n4520 = n2909;
      59'b00000000000000000000000000000000000000000000000010000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000001000000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000100000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000010000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000001000000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000000100000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000000010000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000000001000: n4520 = 3'b000;
      59'b00000000000000000000000000000000000000000000000000000000100: n4520 = n2673;
      59'b00000000000000000000000000000000000000000000000000000000010: n4520 = n2642;
      59'b00000000000000000000000000000000000000000000000000000000001: n4520 = n2475;
      default: n4520 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4523 = n3085;
      59'b00000000000000000000000000000000000000000001000000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4523 = n2911;
      59'b00000000000000000000000000000000000000000000000010000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4523 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4523 = 1'b0;
      default: n4523 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:201:26 */
  assign n4524 = n2476[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  assign n4525 = n2705[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  assign n4526 = n2745[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  assign n4527 = n2815[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  assign n4528 = n2835[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  assign n4529 = n2861[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  assign n4530 = n2980[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n4531 = n3028[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n4532 = n3129[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:201:26 */
  assign n4533 = n2476[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  assign n4534 = n3332[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n4535 = n3374[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  assign n4537 = n3438[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  assign n4539 = n3493[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n4540 = n3609[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  assign n4541 = n4030[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4542 = n4074[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4543 = n4170[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4544 = n4344[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  assign n4545 = n4410[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4548 = n4545;
      59'b00001000000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4548 = n4544;
      59'b00000010000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4548 = n4543;
      59'b00000000010000000000000000000000000000000000000000000000000: n4548 = n4542;
      59'b00000000001000000000000000000000000000000000000000000000000: n4548 = n4541;
      59'b00000000000100000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4548 = n3681;
      59'b00000000000000000000000100000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4548 = n4540;
      59'b00000000000000000000000000010000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4548 = n4539;
      59'b00000000000000000000000000000000100000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4548 = n4537;
      59'b00000000000000000000000000000000001000000000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4548 = n4535;
      59'b00000000000000000000000000000000000010000000000000000000000: n4548 = n4534;
      59'b00000000000000000000000000000000000001000000000000000000000: n4548 = n4533;
      59'b00000000000000000000000000000000000000100000000000000000000: n4548 = n4532;
      59'b00000000000000000000000000000000000000010000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4548 = n4531;
      59'b00000000000000000000000000000000000000000000100000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4548 = n4530;
      59'b00000000000000000000000000000000000000000000001000000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4548 = n4529;
      59'b00000000000000000000000000000000000000000000000001000000000: n4548 = n4528;
      59'b00000000000000000000000000000000000000000000000000100000000: n4548 = n4527;
      59'b00000000000000000000000000000000000000000000000000010000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4548 = n4526;
      59'b00000000000000000000000000000000000000000000000000000001000: n4548 = n4525;
      59'b00000000000000000000000000000000000000000000000000000000100: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4548 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4548 = n4524;
      default: n4548 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:201:26 */
  assign n4549 = n2476[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:312:25 */
  assign n4550 = n2705[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:324:25 */
  assign n4551 = n2745[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  assign n4552 = n2815[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  assign n4553 = n2835[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  assign n4554 = n2861[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  assign n4555 = n2980[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n4556 = n3028[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n4557 = n3129[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:201:26 */
  assign n4558 = n2476[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:744:25 */
  assign n4559 = n3332[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:764:25 */
  assign n4560 = n3374[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  assign n4562 = n3438[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  assign n4564 = n3493[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n4565 = n3609[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  assign n4566 = n4030[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4567 = n4074[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4568 = n4170[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4569 = n4344[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  assign n4570 = n4410[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b01000000000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00100000000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00010000000000000000000000000000000000000000000000000000000: n4573 = n4570;
      59'b00001000000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000100000000000000000000000000000000000000000000000000000: n4573 = n4569;
      59'b00000010000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000001000000000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000100000000000000000000000000000000000000000000000000: n4573 = n4568;
      59'b00000000010000000000000000000000000000000000000000000000000: n4573 = n4567;
      59'b00000000001000000000000000000000000000000000000000000000000: n4573 = n4566;
      59'b00000000000100000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000010000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000001000000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000100000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000010000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000001000000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000100000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000010000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000001000000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000100000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000010000000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000001000000000000000000000000000000000000: n4573 = n3683;
      59'b00000000000000000000000100000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000010000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000001000000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000100000000000000000000000000000000: n4573 = n4565;
      59'b00000000000000000000000000010000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000001000000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000100000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000010000000000000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000001000000000000000000000000000: n4573 = n4564;
      59'b00000000000000000000000000000000100000000000000000000000000: n4573 = 2'b01;
      59'b00000000000000000000000000000000010000000000000000000000000: n4573 = n4562;
      59'b00000000000000000000000000000000001000000000000000000000000: n4573 = 2'b01;
      59'b00000000000000000000000000000000000100000000000000000000000: n4573 = n4560;
      59'b00000000000000000000000000000000000010000000000000000000000: n4573 = n4559;
      59'b00000000000000000000000000000000000001000000000000000000000: n4573 = n4558;
      59'b00000000000000000000000000000000000000100000000000000000000: n4573 = n4557;
      59'b00000000000000000000000000000000000000010000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000001000000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000100000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000010000000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000001000000000000000: n4573 = n4556;
      59'b00000000000000000000000000000000000000000000100000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000010000000000000: n4573 = n4555;
      59'b00000000000000000000000000000000000000000000001000000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000100000000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000010000000000: n4573 = n4554;
      59'b00000000000000000000000000000000000000000000000001000000000: n4573 = n4553;
      59'b00000000000000000000000000000000000000000000000000100000000: n4573 = n4552;
      59'b00000000000000000000000000000000000000000000000000010000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000001000000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000100000: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000010000: n4573 = n4551;
      59'b00000000000000000000000000000000000000000000000000000001000: n4573 = n4550;
      59'b00000000000000000000000000000000000000000000000000000000100: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000010: n4573 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000001: n4573 = n4549;
      default: n4573 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:384:25 */
  assign n4574 = n2815[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:396:25 */
  assign n4575 = n2835[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:421:33 */
  assign n4576 = n2861[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:511:33 */
  assign n4577 = n2980[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:574:33 */
  assign n4578 = n3028[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:688:33 */
  assign n4579 = n3129[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:782:25 */
  assign n4581 = n3438[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:809:25 */
  assign n4583 = n3493[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:843:25 */
  assign n4584 = n3609[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1247:33 */
  assign n4585 = n4030[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1276:25 */
  assign n4586 = n4074[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1305:33 */
  assign n4587 = n4170[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1476:33 */
  assign n4588 = n4344[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1513:33 */
  assign n4589 = n4410[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4592 = n4589;
      59'b00001000000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4592 = n4588;
      59'b00000010000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4592 = n4587;
      59'b00000000010000000000000000000000000000000000000000000000000: n4592 = n4586;
      59'b00000000001000000000000000000000000000000000000000000000000: n4592 = n4585;
      59'b00000000000100000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4592 = n3685;
      59'b00000000000000000000000100000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4592 = n4584;
      59'b00000000000000000000000000010000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4592 = n4583;
      59'b00000000000000000000000000000000100000000000000000000000000: n4592 = 1'b1;
      59'b00000000000000000000000000000000010000000000000000000000000: n4592 = n4581;
      59'b00000000000000000000000000000000001000000000000000000000000: n4592 = 1'b1;
      59'b00000000000000000000000000000000000100000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4592 = n4579;
      59'b00000000000000000000000000000000000000010000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4592 = n4578;
      59'b00000000000000000000000000000000000000000000100000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4592 = n4577;
      59'b00000000000000000000000000000000000000000000001000000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4592 = n4576;
      59'b00000000000000000000000000000000000000000000000001000000000: n4592 = n4575;
      59'b00000000000000000000000000000000000000000000000000100000000: n4592 = n4574;
      59'b00000000000000000000000000000000000000000000000000010000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4592 = n2747;
      59'b00000000000000000000000000000000000000000000000000000001000: n4592 = n2707;
      59'b00000000000000000000000000000000000000000000000000000000100: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4592 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4592 = 1'b0;
      default: n4592 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b01000000000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00100000000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00010000000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00001000000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000100000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000010000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000001000000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000100000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000010000000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000001000000000000000000000000000000000000000000000000: n4598 = n4032;
      59'b00000000000100000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000010000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000001000000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000100000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000010000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000001000000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000100000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000010000000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000001000000000000000000000000000000000000000: n4598 = 4'b1000;
      59'b00000000000000000000100000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000010000000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000001000000000000000000000000000000000000: n4598 = n3688;
      59'b00000000000000000000000100000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000010000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000001000000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000100000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000010000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000001000000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000100000000000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000010000000000000000000000000000: n4598 = 4'b1100;
      59'b00000000000000000000000000000001000000000000000000000000000: n4598 = n3495;
      59'b00000000000000000000000000000000100000000000000000000000000: n4598 = 4'b0010;
      59'b00000000000000000000000000000000010000000000000000000000000: n4598 = n3440;
      59'b00000000000000000000000000000000001000000000000000000000000: n4598 = 4'b0000;
      59'b00000000000000000000000000000000000100000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000010000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000001000000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000100000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000010000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000001000000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000100000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000010000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000001000000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000100000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000010000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000001000000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000100000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000010000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000001000000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000100000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000010000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000001000000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000100000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000010000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000001000: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000000100: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000000010: n4598 = n2485;
      59'b00000000000000000000000000000000000000000000000000000000001: n4598 = n2485;
      default: n4598 = 4'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4606 = n4035;
      59'b00000000000100000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4606 = 1'b1;
      59'b00000000000000000000100000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4606 = n3692;
      59'b00000000000000000000000100000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4606 = 1'b1;
      59'b00000000000000000000000000000001000000000000000000000000000: n4606 = n3498;
      59'b00000000000000000000000000000000100000000000000000000000000: n4606 = 1'b1;
      59'b00000000000000000000000000000000010000000000000000000000000: n4606 = n3443;
      59'b00000000000000000000000000000000001000000000000000000000000: n4606 = 1'b1;
      59'b00000000000000000000000000000000000100000000000000000000000: n4606 = n3377;
      59'b00000000000000000000000000000000000010000000000000000000000: n4606 = n3335;
      59'b00000000000000000000000000000000000001000000000000000000000: n4606 = 1'b1;
      59'b00000000000000000000000000000000000000100000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4606 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4606 = 1'b0;
      default: n4606 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4610 = 1'b1;
      59'b00000000000000000000100000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4610 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4610 = 1'b0;
      default: n4610 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4615 = n3501;
      59'b00000000000000000000000000000000100000000000000000000000000: n4615 = 1'b1;
      59'b00000000000000000000000000000000010000000000000000000000000: n4615 = n3446;
      59'b00000000000000000000000000000000001000000000000000000000000: n4615 = 1'b1;
      59'b00000000000000000000000000000000000100000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4615 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4615 = 1'b0;
      default: n4615 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4618 = n3696;
      59'b00000000000000000000000100000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4618 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4618 = 1'b0;
      default: n4618 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b01000000000000000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00100000000000000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00010000000000000000000000000000000000000000000000000000000: n4621 = n4413;
      59'b00001000000000000000000000000000000000000000000000000000000: n4621 = n4393;
      59'b00000100000000000000000000000000000000000000000000000000000: n4621 = n4348;
      59'b00000010000000000000000000000000000000000000000000000000000: n4621 = n4297;
      59'b00000001000000000000000000000000000000000000000000000000000: n4621 = n4225;
      59'b00000000100000000000000000000000000000000000000000000000000: n4621 = n4173;
      59'b00000000010000000000000000000000000000000000000000000000000: n4621 = n4078;
      59'b00000000001000000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000100000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000010000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000001000000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000100000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000010000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000001000000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000100000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000010000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000001000000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000100000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000010000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000001000000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000100000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000010000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000001000000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000100000000000000000000000000000000: n4621 = n3610;
      59'b00000000000000000000000000010000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000001000000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000100000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000010000000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000001000000000000000000000000000: n4621 = n3505;
      59'b00000000000000000000000000000000100000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000010000000000000000000000000: n4621 = n3450;
      59'b00000000000000000000000000000000001000000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000100000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000010000000000000000000000: n4621 = n3338;
      59'b00000000000000000000000000000000000001000000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000100000000000000000000: n4621 = n3135;
      59'b00000000000000000000000000000000000000010000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000001000000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000000100000000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000000010000000000000000: n4621 = n3089;
      59'b00000000000000000000000000000000000000000001000000000000000: n4621 = n3032;
      59'b00000000000000000000000000000000000000000000100000000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000000000010000000000000: n4621 = n2984;
      59'b00000000000000000000000000000000000000000000001000000000000: n4621 = n2951;
      59'b00000000000000000000000000000000000000000000000100000000000: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000000000000010000000000: n4621 = n2864;
      59'b00000000000000000000000000000000000000000000000001000000000: n4621 = n2838;
      59'b00000000000000000000000000000000000000000000000000100000000: n4621 = n2818;
      59'b00000000000000000000000000000000000000000000000000010000000: n4621 = n2801;
      59'b00000000000000000000000000000000000000000000000000001000000: n4621 = n2781;
      59'b00000000000000000000000000000000000000000000000000000100000: n4621 = n2767;
      59'b00000000000000000000000000000000000000000000000000000010000: n4621 = n2750;
      59'b00000000000000000000000000000000000000000000000000000001000: n4621 = n2710;
      59'b00000000000000000000000000000000000000000000000000000000100: n4621 = n2676;
      59'b00000000000000000000000000000000000000000000000000000000010: n4621 = 3'b111;
      59'b00000000000000000000000000000000000000000000000000000000001: n4621 = 3'b111;
      default: n4621 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4624 = n4416;
      59'b00001000000000000000000000000000000000000000000000000000000: n4624 = n4396;
      59'b00000100000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4624 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4624 = 1'b0;
      default: n4624 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4627 = n4300;
      59'b00000001000000000000000000000000000000000000000000000000000: n4627 = n4228;
      59'b00000000100000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4627 = n3828;
      59'b00000000000000000010000000000000000000000000000000000000000: n4627 = n3767;
      59'b00000000000000000001000000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4627 = n3612;
      59'b00000000000000000000000000010000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4627 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4627 = 1'b0;
      default: n4627 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4630 = n4038;
      59'b00000000000100000000000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4630 = n3998;
      59'b00000000000001000000000000000000000000000000000000000000000: n4630 = n3967;
      59'b00000000000000100000000000000000000000000000000000000000000: n4630 = n3935;
      59'b00000000000000010000000000000000000000000000000000000000000: n4630 = n3904;
      59'b00000000000000001000000000000000000000000000000000000000000: n4630 = n3871;
      59'b00000000000000000100000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4630 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4630 = 1'b0;
      default: n4630 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4634 = 1'b1;
      59'b00000000000010000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4634 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4634 = 1'b0;
      default: n4634 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4637 = n4176;
      59'b00000000010000000000000000000000000000000000000000000000000: n4637 = n4081;
      59'b00000000001000000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4637 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4637 = 1'b0;
      default: n4637 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4640 = n4351;
      59'b00000010000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4640 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4640 = 1'b0;
      default: n4640 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4643 = n4303;
      59'b00000001000000000000000000000000000000000000000000000000000: n4643 = n4231;
      59'b00000000100000000000000000000000000000000000000000000000000: n4643 = n4179;
      59'b00000000010000000000000000000000000000000000000000000000000: n4643 = n4084;
      59'b00000000001000000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4643 = n3831;
      59'b00000000000000000010000000000000000000000000000000000000000: n4643 = n3770;
      59'b00000000000000000001000000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4643 = n3614;
      59'b00000000000000000000000000010000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4643 = n3138;
      59'b00000000000000000000000000000000000000010000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4643 = n2987;
      59'b00000000000000000000000000000000000000000000001000000000000: n4643 = n2954;
      59'b00000000000000000000000000000000000000000000000100000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4643 = n2867;
      59'b00000000000000000000000000000000000000000000000001000000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4643 = n2804;
      59'b00000000000000000000000000000000000000000000000000001000000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4643 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4643 = 1'b0;
      default: n4643 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4646 = n4182;
      59'b00000000010000000000000000000000000000000000000000000000000: n4646 = n4087;
      59'b00000000001000000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4646 = n3834;
      59'b00000000000000000010000000000000000000000000000000000000000: n4646 = n3773;
      59'b00000000000000000001000000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4646 = n3141;
      59'b00000000000000000000000000000000000000010000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4646 = n2990;
      59'b00000000000000000000000000000000000000000000001000000000000: n4646 = n2957;
      59'b00000000000000000000000000000000000000000000000100000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4646 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4646 = 1'b0;
      default: n4646 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4650 = 1'b1;
      59'b00000000000000000000000000000000000000000000010000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4650 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4650 = 1'b0;
      default: n4650 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4654 = 1'b1;
      59'b00000000000000000000000000000000000000000010000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4654 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4654 = 1'b0;
      default: n4654 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4658 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4658 = 1'b1;
      default: n4658 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4662 = 1'b1;
      59'b00000000000000000000000000000000000000000100000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4662 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4662 = 1'b0;
      default: n4662 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4666 = 1'b1;
      59'b00000000000000000000000000000000000000001000000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4666 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4666 = 1'b0;
      default: n4666 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4669 = n3144;
      59'b00000000000000000000000000000000000000010000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4669 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4669 = 1'b0;
      default: n4669 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4672 = n4042;
      59'b00000000000100000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4672 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4672 = 1'b0;
      default: n4672 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4676 = 1'b1;
      59'b00000000000000000000000000000010000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4676 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4676 = 1'b0;
      default: n4676 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4680 = 1'b1;
      59'b00000000000000000000000000000100000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4680 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4680 = 1'b0;
      default: n4680 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4684 = 1'b1;
      59'b00000000000000000000000000001000000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4684 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4684 = 1'b0;
      default: n4684 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b01000000000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00100000000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00010000000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00001000000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000100000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000010000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000001000000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000100000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000010000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000001000000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000100000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000010000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000001000000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000100000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000010000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000001000000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000100000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000010000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000001000000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000100000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000010000000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000001000000000000000000000000000000000000: n4687 = n3699;
      59'b00000000000000000000000100000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000010000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000001000000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000100000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000010000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000001000000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000100000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000010000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000001000000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000100000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000010000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000001000000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000100000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000010000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000001000000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000100000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000010000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000001000000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000100000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000010000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000001000000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000100000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000010000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000001000000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000100000000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000010000000000: n4687 = n2870;
      59'b00000000000000000000000000000000000000000000000001000000000: n4687 = n2841;
      59'b00000000000000000000000000000000000000000000000000100000000: n4687 = n2821;
      59'b00000000000000000000000000000000000000000000000000010000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000001000000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000100000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000010000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000001000: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000100: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000010: n4687 = 2'b00;
      59'b00000000000000000000000000000000000000000000000000000000001: n4687 = 2'b00;
      default: n4687 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4691 = 1'b1;
      59'b00000000000000000000000001000000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4691 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4691 = 1'b0;
      default: n4691 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4695 = 1'b1;
      59'b00000000000000000000000010000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4695 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4695 = 1'b0;
      default: n4695 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4699 = 1'b1;
      59'b00000000000000000000000000100000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4699 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4699 = 1'b0;
      default: n4699 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4702 = n4045;
      59'b00000000000100000000000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4702 = n4001;
      59'b00000000000001000000000000000000000000000000000000000000000: n4702 = n3970;
      59'b00000000000000100000000000000000000000000000000000000000000: n4702 = n3938;
      59'b00000000000000010000000000000000000000000000000000000000000: n4702 = n3907;
      59'b00000000000000001000000000000000000000000000000000000000000: n4702 = n3874;
      59'b00000000000000000100000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4702 = n3703;
      59'b00000000000000000000000100000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4702 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4702 = 1'b0;
      default: n4702 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4705 = n4419;
      59'b00001000000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4705 = n4355;
      59'b00000010000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4705 = n4186;
      59'b00000000010000000000000000000000000000000000000000000000000: n4705 = n4091;
      59'b00000000001000000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000100000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000001000000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000100000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000010000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000001000000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000100000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000100000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4705 = n3615;
      59'b00000000000000000000000000010000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4705 = n3508;
      59'b00000000000000000000000000000000100000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4705 = n3453;
      59'b00000000000000000000000000000000001000000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4705 = n3148;
      59'b00000000000000000000000000000000000000010000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4705 = n3036;
      59'b00000000000000000000000000000000000000000000100000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4705 = n2994;
      59'b00000000000000000000000000000000000000000000001000000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4705 = n2873;
      59'b00000000000000000000000000000000000000000000000001000000000: n4705 = n2844;
      59'b00000000000000000000000000000000000000000000000000100000000: n4705 = n2824;
      59'b00000000000000000000000000000000000000000000000000010000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4705 = n2753;
      59'b00000000000000000000000000000000000000000000000000000001000: n4705 = n2713;
      59'b00000000000000000000000000000000000000000000000000000000100: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4705 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4705 = 1'b0;
      default: n4705 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  always @*
    case (n4431)
      59'b10000000000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b01000000000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00100000000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00010000000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00001000000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000100000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000010000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000001000000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000100000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000010000000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000001000000000000000000000000000000000000000000000000: n4708 = n4048;
      59'b00000000000100000000000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000010000000000000000000000000000000000000000000000: n4708 = n4003;
      59'b00000000000001000000000000000000000000000000000000000000000: n4708 = n3972;
      59'b00000000000000100000000000000000000000000000000000000000000: n4708 = n3940;
      59'b00000000000000010000000000000000000000000000000000000000000: n4708 = n3909;
      59'b00000000000000001000000000000000000000000000000000000000000: n4708 = n3877;
      59'b00000000000000000100000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000010000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000001000000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000100000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000010000000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000001000000000000000000000000000000000000: n4708 = n3707;
      59'b00000000000000000000000100000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000010000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000001000000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000100000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000010000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000001000000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000100000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000010000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000001000000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000100000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000010000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000001000000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000100000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000010000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000001000000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000100000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000010000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000001000000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000100000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000010000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000001000000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000100000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000010000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000001000000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000100000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000010000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000001000000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000100000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000010000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000001000000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000100000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000010000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000001000: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000100: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000010: n4708 = 1'b0;
      59'b00000000000000000000000000000000000000000000000000000000001: n4708 = 1'b0;
      default: n4708 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:266:17 */
  assign n4710 = iset == 2'b00;
  /*# upstream/rtl/T80/T80_MCode.vhd:1556:54 */
  assign n4711 = ir[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1557:54 */
  assign n4712 = ir[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:44 */
  assign n4714 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80_MCode.vhd:1577:51 */
  assign n4716 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1577:41 */
  assign n4719 = n4716 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1577:41 */
  assign n4721 = n4716 ? 4'b1000 : n2485;
  /*# upstream/rtl/T80/T80_MCode.vhd:1577:41 */
  assign n4724 = n4716 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:46 */
  assign n4725 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1587:41 */
  assign n4727 = n4725 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1587:48 */
  assign n4729 = n4725 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1587:48 */
  assign n4730 = n4727 | n4729;
  /*# upstream/rtl/T80/T80_MCode.vhd:1589:41 */
  assign n4732 = n4725 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1595:41 */
  assign n4734 = n4725 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  assign n4735 = {n4734, n4732, n4730};
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4737 = n2482;
      3'b010: n4737 = 3'b100;
      3'b001: n4737 = n2482;
      default: n4737 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4740 = 1'b0;
      3'b010: n4740 = 1'b1;
      3'b001: n4740 = 1'b0;
      default: n4740 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4742 = n2485;
      3'b010: n4742 = 4'b1000;
      3'b001: n4742 = n2485;
      default: n4742 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4745 = 1'b0;
      3'b010: n4745 = 1'b1;
      3'b001: n4745 = 1'b0;
      default: n4745 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4749 = 3'b111;
      3'b010: n4749 = 3'b010;
      3'b001: n4749 = 3'b010;
      default: n4749 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1586:41 */
  always @*
    case (n4735)
      3'b100: n4752 = 1'b1;
      3'b010: n4752 = 1'b0;
      3'b001: n4752 = 1'b0;
      default: n4752 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4755 = n4714 ? 3'b001 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4756 = n4714 ? n2482 : n4737;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4757 = n4714 ? n4719 : n4740;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4758 = n4714 ? n4721 : n4742;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4759 = n4714 ? n4724 : n4745;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4761 = n4714 ? 3'b111 : n4749;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4763 = n4714 ? 1'b0 : n4752;
  /*# upstream/rtl/T80/T80_MCode.vhd:1576:33 */
  assign n4766 = n4714 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:25 */
  assign n4768 = ir == 8'b00000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:40 */
  assign n4770 = ir == 8'b00000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:40 */
  assign n4771 = n4768 | n4770;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:51 */
  assign n4773 = ir == 8'b00000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:51 */
  assign n4774 = n4771 | n4773;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:62 */
  assign n4776 = ir == 8'b00000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:62 */
  assign n4777 = n4774 | n4776;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:73 */
  assign n4779 = ir == 8'b00000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:73 */
  assign n4780 = n4777 | n4779;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:84 */
  assign n4782 = ir == 8'b00000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:84 */
  assign n4783 = n4780 | n4782;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:95 */
  assign n4785 = ir == 8'b00000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1560:95 */
  assign n4786 = n4783 | n4785;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:33 */
  assign n4788 = ir == 8'b00010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:33 */
  assign n4789 = n4786 | n4788;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:44 */
  assign n4791 = ir == 8'b00010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:44 */
  assign n4792 = n4789 | n4791;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:55 */
  assign n4794 = ir == 8'b00010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:55 */
  assign n4795 = n4792 | n4794;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:66 */
  assign n4797 = ir == 8'b00010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:66 */
  assign n4798 = n4795 | n4797;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:77 */
  assign n4800 = ir == 8'b00010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:77 */
  assign n4801 = n4798 | n4800;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:88 */
  assign n4803 = ir == 8'b00010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:88 */
  assign n4804 = n4801 | n4803;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:99 */
  assign n4806 = ir == 8'b00010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1561:99 */
  assign n4807 = n4804 | n4806;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:33 */
  assign n4809 = ir == 8'b00001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:33 */
  assign n4810 = n4807 | n4809;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:44 */
  assign n4812 = ir == 8'b00001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:44 */
  assign n4813 = n4810 | n4812;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:55 */
  assign n4815 = ir == 8'b00001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:55 */
  assign n4816 = n4813 | n4815;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:66 */
  assign n4818 = ir == 8'b00001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:66 */
  assign n4819 = n4816 | n4818;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:77 */
  assign n4821 = ir == 8'b00001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:77 */
  assign n4822 = n4819 | n4821;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:88 */
  assign n4824 = ir == 8'b00001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:88 */
  assign n4825 = n4822 | n4824;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:99 */
  assign n4827 = ir == 8'b00001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1562:99 */
  assign n4828 = n4825 | n4827;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:33 */
  assign n4830 = ir == 8'b00011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:33 */
  assign n4831 = n4828 | n4830;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:44 */
  assign n4833 = ir == 8'b00011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:44 */
  assign n4834 = n4831 | n4833;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:55 */
  assign n4836 = ir == 8'b00011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:55 */
  assign n4837 = n4834 | n4836;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:66 */
  assign n4839 = ir == 8'b00011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:66 */
  assign n4840 = n4837 | n4839;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:77 */
  assign n4842 = ir == 8'b00011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:77 */
  assign n4843 = n4840 | n4842;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:88 */
  assign n4845 = ir == 8'b00011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:88 */
  assign n4846 = n4843 | n4845;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:99 */
  assign n4848 = ir == 8'b00011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1563:99 */
  assign n4849 = n4846 | n4848;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:33 */
  assign n4851 = ir == 8'b00100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:33 */
  assign n4852 = n4849 | n4851;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:44 */
  assign n4854 = ir == 8'b00100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:44 */
  assign n4855 = n4852 | n4854;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:55 */
  assign n4857 = ir == 8'b00100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:55 */
  assign n4858 = n4855 | n4857;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:66 */
  assign n4860 = ir == 8'b00100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:66 */
  assign n4861 = n4858 | n4860;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:77 */
  assign n4863 = ir == 8'b00100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:77 */
  assign n4864 = n4861 | n4863;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:88 */
  assign n4866 = ir == 8'b00100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:88 */
  assign n4867 = n4864 | n4866;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:99 */
  assign n4869 = ir == 8'b00100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1564:99 */
  assign n4870 = n4867 | n4869;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:33 */
  assign n4872 = ir == 8'b00101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:33 */
  assign n4873 = n4870 | n4872;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:44 */
  assign n4875 = ir == 8'b00101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:44 */
  assign n4876 = n4873 | n4875;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:55 */
  assign n4878 = ir == 8'b00101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:55 */
  assign n4879 = n4876 | n4878;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:66 */
  assign n4881 = ir == 8'b00101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:66 */
  assign n4882 = n4879 | n4881;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:77 */
  assign n4884 = ir == 8'b00101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:77 */
  assign n4885 = n4882 | n4884;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:88 */
  assign n4887 = ir == 8'b00101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:88 */
  assign n4888 = n4885 | n4887;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:99 */
  assign n4890 = ir == 8'b00101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1565:99 */
  assign n4891 = n4888 | n4890;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:33 */
  assign n4893 = ir == 8'b00110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:33 */
  assign n4894 = n4891 | n4893;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:44 */
  assign n4896 = ir == 8'b00110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:44 */
  assign n4897 = n4894 | n4896;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:55 */
  assign n4899 = ir == 8'b00110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:55 */
  assign n4900 = n4897 | n4899;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:66 */
  assign n4902 = ir == 8'b00110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:66 */
  assign n4903 = n4900 | n4902;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:77 */
  assign n4905 = ir == 8'b00110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:77 */
  assign n4906 = n4903 | n4905;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:88 */
  assign n4908 = ir == 8'b00110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:88 */
  assign n4909 = n4906 | n4908;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:99 */
  assign n4911 = ir == 8'b00110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1566:99 */
  assign n4912 = n4909 | n4911;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:33 */
  assign n4914 = ir == 8'b00111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:33 */
  assign n4915 = n4912 | n4914;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:44 */
  assign n4917 = ir == 8'b00111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:44 */
  assign n4918 = n4915 | n4917;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:55 */
  assign n4920 = ir == 8'b00111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:55 */
  assign n4921 = n4918 | n4920;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:66 */
  assign n4923 = ir == 8'b00111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:66 */
  assign n4924 = n4921 | n4923;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:77 */
  assign n4926 = ir == 8'b00111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:77 */
  assign n4927 = n4924 | n4926;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:88 */
  assign n4929 = ir == 8'b00111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:88 */
  assign n4930 = n4927 | n4929;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:99 */
  assign n4932 = ir == 8'b00111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1567:99 */
  assign n4933 = n4930 | n4932;
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:38 */
  assign n4934 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1612:33 */
  assign n4936 = n4934 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1612:40 */
  assign n4938 = n4934 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1612:40 */
  assign n4939 = n4936 | n4938;
  /*# upstream/rtl/T80/T80_MCode.vhd:1614:33 */
  assign n4941 = n4934 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1620:33 */
  assign n4943 = n4934 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  assign n4944 = {n4943, n4941, n4939};
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4946 = n2482;
      3'b010: n4946 = 3'b100;
      3'b001: n4946 = n2482;
      default: n4946 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4949 = 1'b0;
      3'b010: n4949 = 1'b1;
      3'b001: n4949 = 1'b0;
      default: n4949 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4951 = n2485;
      3'b010: n4951 = 4'b1000;
      3'b001: n4951 = n2485;
      default: n4951 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4954 = 1'b0;
      3'b010: n4954 = 1'b1;
      3'b001: n4954 = 1'b0;
      default: n4954 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4958 = 3'b111;
      3'b010: n4958 = 3'b010;
      3'b001: n4958 = 3'b010;
      default: n4958 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1611:33 */
  always @*
    case (n4944)
      3'b100: n4961 = 1'b1;
      3'b010: n4961 = 1'b0;
      3'b001: n4961 = 1'b0;
      default: n4961 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:25 */
  assign n4963 = ir == 8'b00000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:40 */
  assign n4965 = ir == 8'b00010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:40 */
  assign n4966 = n4963 | n4965;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:51 */
  assign n4968 = ir == 8'b00001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:51 */
  assign n4969 = n4966 | n4968;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:62 */
  assign n4971 = ir == 8'b00011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:62 */
  assign n4972 = n4969 | n4971;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:73 */
  assign n4974 = ir == 8'b00101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:73 */
  assign n4975 = n4972 | n4974;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:84 */
  assign n4977 = ir == 8'b00111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:84 */
  assign n4978 = n4975 | n4977;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:95 */
  assign n4980 = ir == 8'b00100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:95 */
  assign n4981 = n4978 | n4980;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:106 */
  assign n4983 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1601:106 */
  assign n4984 = n4981 | n4983;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:44 */
  assign n4986 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80_MCode.vhd:1634:51 */
  assign n4988 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1635:72 */
  assign n4989 = ir[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n4990 = n5013 ? n4989 : n4712;
  /*# upstream/rtl/T80/T80_MCode.vhd:1634:41 */
  assign n4992 = n4988 ? 4'b1001 : n2485;
  /*# upstream/rtl/T80/T80_MCode.vhd:1642:46 */
  assign n4993 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1643:41 */
  assign n4995 = n4993 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1643:48 */
  assign n4997 = n4993 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1643:48 */
  assign n4998 = n4995 | n4997;
  /*# upstream/rtl/T80/T80_MCode.vhd:1645:41 */
  assign n5000 = n4993 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1642:41 */
  assign n5001 = {n5000, n4998};
  /*# upstream/rtl/T80/T80_MCode.vhd:1642:41 */
  always @*
    case (n5001)
      2'b10: n5003 = 3'b100;
      2'b01: n5003 = n2482;
      default: n5003 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1642:41 */
  always @*
    case (n5001)
      2'b10: n5005 = 4'b1001;
      2'b01: n5005 = n2485;
      default: n5005 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1642:41 */
  always @*
    case (n5001)
      2'b10: n5008 = 3'b111;
      2'b01: n5008 = 3'b010;
      default: n5008 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5011 = n4986 ? 3'b001 : 3'b010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5012 = n4986 ? n2482 : n5003;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5013 = n4988 & n4986;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5014 = n4986 ? n4992 : n5005;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5016 = n4986 ? 3'b111 : n5008;
  /*# upstream/rtl/T80/T80_MCode.vhd:1633:33 */
  assign n5019 = n4986 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:25 */
  assign n5021 = ir == 8'b01000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:40 */
  assign n5023 = ir == 8'b01000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:40 */
  assign n5024 = n5021 | n5023;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:51 */
  assign n5026 = ir == 8'b01000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:51 */
  assign n5027 = n5024 | n5026;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:62 */
  assign n5029 = ir == 8'b01000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:62 */
  assign n5030 = n5027 | n5029;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:73 */
  assign n5032 = ir == 8'b01000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:73 */
  assign n5033 = n5030 | n5032;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:84 */
  assign n5035 = ir == 8'b01000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:84 */
  assign n5036 = n5033 | n5035;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:95 */
  assign n5038 = ir == 8'b01000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1624:95 */
  assign n5039 = n5036 | n5038;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:33 */
  assign n5041 = ir == 8'b01001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:33 */
  assign n5042 = n5039 | n5041;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:44 */
  assign n5044 = ir == 8'b01001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:44 */
  assign n5045 = n5042 | n5044;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:55 */
  assign n5047 = ir == 8'b01001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:55 */
  assign n5048 = n5045 | n5047;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:66 */
  assign n5050 = ir == 8'b01001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:66 */
  assign n5051 = n5048 | n5050;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:77 */
  assign n5053 = ir == 8'b01001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:77 */
  assign n5054 = n5051 | n5053;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:88 */
  assign n5056 = ir == 8'b01001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:88 */
  assign n5057 = n5054 | n5056;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:99 */
  assign n5059 = ir == 8'b01001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1625:99 */
  assign n5060 = n5057 | n5059;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:33 */
  assign n5062 = ir == 8'b01010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:33 */
  assign n5063 = n5060 | n5062;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:44 */
  assign n5065 = ir == 8'b01010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:44 */
  assign n5066 = n5063 | n5065;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:55 */
  assign n5068 = ir == 8'b01010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:55 */
  assign n5069 = n5066 | n5068;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:66 */
  assign n5071 = ir == 8'b01010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:66 */
  assign n5072 = n5069 | n5071;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:77 */
  assign n5074 = ir == 8'b01010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:77 */
  assign n5075 = n5072 | n5074;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:88 */
  assign n5077 = ir == 8'b01010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:88 */
  assign n5078 = n5075 | n5077;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:99 */
  assign n5080 = ir == 8'b01010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1626:99 */
  assign n5081 = n5078 | n5080;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:33 */
  assign n5083 = ir == 8'b01011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:33 */
  assign n5084 = n5081 | n5083;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:44 */
  assign n5086 = ir == 8'b01011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:44 */
  assign n5087 = n5084 | n5086;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:55 */
  assign n5089 = ir == 8'b01011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:55 */
  assign n5090 = n5087 | n5089;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:66 */
  assign n5092 = ir == 8'b01011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:66 */
  assign n5093 = n5090 | n5092;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:77 */
  assign n5095 = ir == 8'b01011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:77 */
  assign n5096 = n5093 | n5095;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:88 */
  assign n5098 = ir == 8'b01011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:88 */
  assign n5099 = n5096 | n5098;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:99 */
  assign n5101 = ir == 8'b01011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1627:99 */
  assign n5102 = n5099 | n5101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:33 */
  assign n5104 = ir == 8'b01100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:33 */
  assign n5105 = n5102 | n5104;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:44 */
  assign n5107 = ir == 8'b01100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:44 */
  assign n5108 = n5105 | n5107;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:55 */
  assign n5110 = ir == 8'b01100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:55 */
  assign n5111 = n5108 | n5110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:66 */
  assign n5113 = ir == 8'b01100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:66 */
  assign n5114 = n5111 | n5113;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:77 */
  assign n5116 = ir == 8'b01100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:77 */
  assign n5117 = n5114 | n5116;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:88 */
  assign n5119 = ir == 8'b01100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:88 */
  assign n5120 = n5117 | n5119;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:99 */
  assign n5122 = ir == 8'b01100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1628:99 */
  assign n5123 = n5120 | n5122;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:33 */
  assign n5125 = ir == 8'b01101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:33 */
  assign n5126 = n5123 | n5125;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:44 */
  assign n5128 = ir == 8'b01101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:44 */
  assign n5129 = n5126 | n5128;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:55 */
  assign n5131 = ir == 8'b01101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:55 */
  assign n5132 = n5129 | n5131;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:66 */
  assign n5134 = ir == 8'b01101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:66 */
  assign n5135 = n5132 | n5134;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:77 */
  assign n5137 = ir == 8'b01101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:77 */
  assign n5138 = n5135 | n5137;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:88 */
  assign n5140 = ir == 8'b01101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:88 */
  assign n5141 = n5138 | n5140;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:99 */
  assign n5143 = ir == 8'b01101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1629:99 */
  assign n5144 = n5141 | n5143;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:33 */
  assign n5146 = ir == 8'b01110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:33 */
  assign n5147 = n5144 | n5146;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:44 */
  assign n5149 = ir == 8'b01110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:44 */
  assign n5150 = n5147 | n5149;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:55 */
  assign n5152 = ir == 8'b01110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:55 */
  assign n5153 = n5150 | n5152;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:66 */
  assign n5155 = ir == 8'b01110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:66 */
  assign n5156 = n5153 | n5155;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:77 */
  assign n5158 = ir == 8'b01110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:77 */
  assign n5159 = n5156 | n5158;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:88 */
  assign n5161 = ir == 8'b01110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:88 */
  assign n5162 = n5159 | n5161;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:99 */
  assign n5164 = ir == 8'b01110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1630:99 */
  assign n5165 = n5162 | n5164;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:33 */
  assign n5167 = ir == 8'b01111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:33 */
  assign n5168 = n5165 | n5167;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:44 */
  assign n5170 = ir == 8'b01111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:44 */
  assign n5171 = n5168 | n5170;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:55 */
  assign n5173 = ir == 8'b01111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:55 */
  assign n5174 = n5171 | n5173;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:66 */
  assign n5176 = ir == 8'b01111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:66 */
  assign n5177 = n5174 | n5176;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:77 */
  assign n5179 = ir == 8'b01111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:77 */
  assign n5180 = n5177 | n5179;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:88 */
  assign n5182 = ir == 8'b01111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:88 */
  assign n5183 = n5180 | n5182;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:99 */
  assign n5185 = ir == 8'b01111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1631:99 */
  assign n5186 = n5183 | n5185;
  /*# upstream/rtl/T80/T80_MCode.vhd:1655:38 */
  assign n5187 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1656:33 */
  assign n5189 = n5187 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1656:40 */
  assign n5191 = n5187 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1656:40 */
  assign n5192 = n5189 | n5191;
  /*# upstream/rtl/T80/T80_MCode.vhd:1658:33 */
  assign n5194 = n5187 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1655:33 */
  assign n5195 = {n5194, n5192};
  /*# upstream/rtl/T80/T80_MCode.vhd:1655:33 */
  always @*
    case (n5195)
      2'b10: n5197 = 3'b100;
      2'b01: n5197 = n2482;
      default: n5197 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1655:33 */
  always @*
    case (n5195)
      2'b10: n5199 = 4'b1001;
      2'b01: n5199 = n2485;
      default: n5199 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1655:33 */
  always @*
    case (n5195)
      2'b10: n5202 = 3'b111;
      2'b01: n5202 = 3'b010;
      default: n5202 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:25 */
  assign n5204 = ir == 8'b01000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:40 */
  assign n5206 = ir == 8'b01001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:40 */
  assign n5207 = n5204 | n5206;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:51 */
  assign n5209 = ir == 8'b01010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:51 */
  assign n5210 = n5207 | n5209;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:62 */
  assign n5212 = ir == 8'b01011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:62 */
  assign n5213 = n5210 | n5212;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:73 */
  assign n5215 = ir == 8'b01100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:73 */
  assign n5216 = n5213 | n5215;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:84 */
  assign n5218 = ir == 8'b01101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:84 */
  assign n5219 = n5216 | n5218;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:95 */
  assign n5221 = ir == 8'b01110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:95 */
  assign n5222 = n5219 | n5221;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:106 */
  assign n5224 = ir == 8'b01111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1652:106 */
  assign n5225 = n5222 | n5224;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:44 */
  assign n5227 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80_MCode.vhd:1673:51 */
  assign n5229 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1673:41 */
  assign n5232 = n5229 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1673:41 */
  assign n5234 = n5229 ? 4'b1010 : n2485;
  /*# upstream/rtl/T80/T80_MCode.vhd:1673:41 */
  assign n5237 = n5229 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:46 */
  assign n5238 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1683:41 */
  assign n5240 = n5238 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1683:48 */
  assign n5242 = n5238 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1683:48 */
  assign n5243 = n5240 | n5242;
  /*# upstream/rtl/T80/T80_MCode.vhd:1685:41 */
  assign n5245 = n5238 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1691:41 */
  assign n5247 = n5238 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  assign n5248 = {n5247, n5245, n5243};
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5250 = n2482;
      3'b010: n5250 = 3'b100;
      3'b001: n5250 = n2482;
      default: n5250 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5253 = 1'b0;
      3'b010: n5253 = 1'b1;
      3'b001: n5253 = 1'b0;
      default: n5253 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5255 = n2485;
      3'b010: n5255 = 4'b1010;
      3'b001: n5255 = n2485;
      default: n5255 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5258 = 1'b0;
      3'b010: n5258 = 1'b1;
      3'b001: n5258 = 1'b0;
      default: n5258 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5262 = 3'b111;
      3'b010: n5262 = 3'b010;
      3'b001: n5262 = 3'b010;
      default: n5262 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1682:41 */
  always @*
    case (n5248)
      3'b100: n5265 = 1'b1;
      3'b010: n5265 = 1'b0;
      3'b001: n5265 = 1'b0;
      default: n5265 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5268 = n5227 ? 3'b001 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5269 = n5227 ? n2482 : n5250;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5270 = n5227 ? n5232 : n5253;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5271 = n5227 ? n5234 : n5255;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5272 = n5227 ? n5237 : n5258;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5274 = n5227 ? 3'b111 : n5262;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5276 = n5227 ? 1'b0 : n5265;
  /*# upstream/rtl/T80/T80_MCode.vhd:1672:33 */
  assign n5279 = n5227 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:25 */
  assign n5281 = ir == 8'b11000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:40 */
  assign n5283 = ir == 8'b11000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:40 */
  assign n5284 = n5281 | n5283;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:51 */
  assign n5286 = ir == 8'b11000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:51 */
  assign n5287 = n5284 | n5286;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:62 */
  assign n5289 = ir == 8'b11000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:62 */
  assign n5290 = n5287 | n5289;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:73 */
  assign n5292 = ir == 8'b11000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:73 */
  assign n5293 = n5290 | n5292;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:84 */
  assign n5295 = ir == 8'b11000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:84 */
  assign n5296 = n5293 | n5295;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:95 */
  assign n5298 = ir == 8'b11000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1663:95 */
  assign n5299 = n5296 | n5298;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:33 */
  assign n5301 = ir == 8'b11001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:33 */
  assign n5302 = n5299 | n5301;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:44 */
  assign n5304 = ir == 8'b11001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:44 */
  assign n5305 = n5302 | n5304;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:55 */
  assign n5307 = ir == 8'b11001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:55 */
  assign n5308 = n5305 | n5307;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:66 */
  assign n5310 = ir == 8'b11001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:66 */
  assign n5311 = n5308 | n5310;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:77 */
  assign n5313 = ir == 8'b11001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:77 */
  assign n5314 = n5311 | n5313;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:88 */
  assign n5316 = ir == 8'b11001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:88 */
  assign n5317 = n5314 | n5316;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:99 */
  assign n5319 = ir == 8'b11001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1664:99 */
  assign n5320 = n5317 | n5319;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:33 */
  assign n5322 = ir == 8'b11010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:33 */
  assign n5323 = n5320 | n5322;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:44 */
  assign n5325 = ir == 8'b11010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:44 */
  assign n5326 = n5323 | n5325;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:55 */
  assign n5328 = ir == 8'b11010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:55 */
  assign n5329 = n5326 | n5328;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:66 */
  assign n5331 = ir == 8'b11010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:66 */
  assign n5332 = n5329 | n5331;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:77 */
  assign n5334 = ir == 8'b11010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:77 */
  assign n5335 = n5332 | n5334;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:88 */
  assign n5337 = ir == 8'b11010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:88 */
  assign n5338 = n5335 | n5337;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:99 */
  assign n5340 = ir == 8'b11010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1665:99 */
  assign n5341 = n5338 | n5340;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:33 */
  assign n5343 = ir == 8'b11011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:33 */
  assign n5344 = n5341 | n5343;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:44 */
  assign n5346 = ir == 8'b11011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:44 */
  assign n5347 = n5344 | n5346;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:55 */
  assign n5349 = ir == 8'b11011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:55 */
  assign n5350 = n5347 | n5349;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:66 */
  assign n5352 = ir == 8'b11011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:66 */
  assign n5353 = n5350 | n5352;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:77 */
  assign n5355 = ir == 8'b11011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:77 */
  assign n5356 = n5353 | n5355;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:88 */
  assign n5358 = ir == 8'b11011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:88 */
  assign n5359 = n5356 | n5358;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:99 */
  assign n5361 = ir == 8'b11011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1666:99 */
  assign n5362 = n5359 | n5361;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:33 */
  assign n5364 = ir == 8'b11100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:33 */
  assign n5365 = n5362 | n5364;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:44 */
  assign n5367 = ir == 8'b11100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:44 */
  assign n5368 = n5365 | n5367;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:55 */
  assign n5370 = ir == 8'b11100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:55 */
  assign n5371 = n5368 | n5370;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:66 */
  assign n5373 = ir == 8'b11100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:66 */
  assign n5374 = n5371 | n5373;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:77 */
  assign n5376 = ir == 8'b11100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:77 */
  assign n5377 = n5374 | n5376;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:88 */
  assign n5379 = ir == 8'b11100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:88 */
  assign n5380 = n5377 | n5379;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:99 */
  assign n5382 = ir == 8'b11100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1667:99 */
  assign n5383 = n5380 | n5382;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:33 */
  assign n5385 = ir == 8'b11101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:33 */
  assign n5386 = n5383 | n5385;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:44 */
  assign n5388 = ir == 8'b11101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:44 */
  assign n5389 = n5386 | n5388;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:55 */
  assign n5391 = ir == 8'b11101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:55 */
  assign n5392 = n5389 | n5391;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:66 */
  assign n5394 = ir == 8'b11101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:66 */
  assign n5395 = n5392 | n5394;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:77 */
  assign n5397 = ir == 8'b11101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:77 */
  assign n5398 = n5395 | n5397;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:88 */
  assign n5400 = ir == 8'b11101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:88 */
  assign n5401 = n5398 | n5400;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:99 */
  assign n5403 = ir == 8'b11101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1668:99 */
  assign n5404 = n5401 | n5403;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:33 */
  assign n5406 = ir == 8'b11110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:33 */
  assign n5407 = n5404 | n5406;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:44 */
  assign n5409 = ir == 8'b11110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:44 */
  assign n5410 = n5407 | n5409;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:55 */
  assign n5412 = ir == 8'b11110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:55 */
  assign n5413 = n5410 | n5412;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:66 */
  assign n5415 = ir == 8'b11110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:66 */
  assign n5416 = n5413 | n5415;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:77 */
  assign n5418 = ir == 8'b11110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:77 */
  assign n5419 = n5416 | n5418;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:88 */
  assign n5421 = ir == 8'b11110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:88 */
  assign n5422 = n5419 | n5421;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:99 */
  assign n5424 = ir == 8'b11110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1669:99 */
  assign n5425 = n5422 | n5424;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:33 */
  assign n5427 = ir == 8'b11111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:33 */
  assign n5428 = n5425 | n5427;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:44 */
  assign n5430 = ir == 8'b11111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:44 */
  assign n5431 = n5428 | n5430;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:55 */
  assign n5433 = ir == 8'b11111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:55 */
  assign n5434 = n5431 | n5433;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:66 */
  assign n5436 = ir == 8'b11111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:66 */
  assign n5437 = n5434 | n5436;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:77 */
  assign n5439 = ir == 8'b11111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:77 */
  assign n5440 = n5437 | n5439;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:88 */
  assign n5442 = ir == 8'b11111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:88 */
  assign n5443 = n5440 | n5442;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:99 */
  assign n5445 = ir == 8'b11111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1670:99 */
  assign n5446 = n5443 | n5445;
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:38 */
  assign n5447 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1701:33 */
  assign n5449 = n5447 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1701:40 */
  assign n5451 = n5447 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1701:40 */
  assign n5452 = n5449 | n5451;
  /*# upstream/rtl/T80/T80_MCode.vhd:1703:33 */
  assign n5454 = n5447 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1709:33 */
  assign n5456 = n5447 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  assign n5457 = {n5456, n5454, n5452};
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5459 = n2482;
      3'b010: n5459 = 3'b100;
      3'b001: n5459 = n2482;
      default: n5459 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5462 = 1'b0;
      3'b010: n5462 = 1'b1;
      3'b001: n5462 = 1'b0;
      default: n5462 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5464 = n2485;
      3'b010: n5464 = 4'b1010;
      3'b001: n5464 = n2485;
      default: n5464 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5467 = 1'b0;
      3'b010: n5467 = 1'b1;
      3'b001: n5467 = 1'b0;
      default: n5467 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5471 = 3'b111;
      3'b010: n5471 = 3'b010;
      3'b001: n5471 = 3'b010;
      default: n5471 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1700:33 */
  always @*
    case (n5457)
      3'b100: n5474 = 1'b1;
      3'b010: n5474 = 1'b0;
      3'b001: n5474 = 1'b0;
      default: n5474 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:25 */
  assign n5476 = ir == 8'b11000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:40 */
  assign n5478 = ir == 8'b11001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:40 */
  assign n5479 = n5476 | n5478;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:51 */
  assign n5481 = ir == 8'b11010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:51 */
  assign n5482 = n5479 | n5481;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:62 */
  assign n5484 = ir == 8'b11011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:62 */
  assign n5485 = n5482 | n5484;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:73 */
  assign n5487 = ir == 8'b11100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:73 */
  assign n5488 = n5485 | n5487;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:84 */
  assign n5490 = ir == 8'b11101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:84 */
  assign n5491 = n5488 | n5490;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:95 */
  assign n5493 = ir == 8'b11110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:95 */
  assign n5494 = n5491 | n5493;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:106 */
  assign n5496 = ir == 8'b11111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1697:106 */
  assign n5497 = n5494 | n5496;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:44 */
  assign n5499 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80_MCode.vhd:1723:51 */
  assign n5501 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1723:41 */
  assign n5504 = n5501 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1723:41 */
  assign n5506 = n5501 ? 4'b1011 : n2485;
  /*# upstream/rtl/T80/T80_MCode.vhd:1723:41 */
  assign n5509 = n5501 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:46 */
  assign n5510 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1733:41 */
  assign n5512 = n5510 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1733:48 */
  assign n5514 = n5510 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1733:48 */
  assign n5515 = n5512 | n5514;
  /*# upstream/rtl/T80/T80_MCode.vhd:1735:41 */
  assign n5517 = n5510 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1741:41 */
  assign n5519 = n5510 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  assign n5520 = {n5519, n5517, n5515};
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5522 = n2482;
      3'b010: n5522 = 3'b100;
      3'b001: n5522 = n2482;
      default: n5522 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5525 = 1'b0;
      3'b010: n5525 = 1'b1;
      3'b001: n5525 = 1'b0;
      default: n5525 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5527 = n2485;
      3'b010: n5527 = 4'b1011;
      3'b001: n5527 = n2485;
      default: n5527 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5530 = 1'b0;
      3'b010: n5530 = 1'b1;
      3'b001: n5530 = 1'b0;
      default: n5530 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5534 = 3'b111;
      3'b010: n5534 = 3'b010;
      3'b001: n5534 = 3'b010;
      default: n5534 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1732:41 */
  always @*
    case (n5520)
      3'b100: n5537 = 1'b1;
      3'b010: n5537 = 1'b0;
      3'b001: n5537 = 1'b0;
      default: n5537 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5540 = n5499 ? 3'b001 : 3'b011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5541 = n5499 ? n2482 : n5522;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5542 = n5499 ? n5504 : n5525;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5543 = n5499 ? n5506 : n5527;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5544 = n5499 ? n5509 : n5530;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5546 = n5499 ? 3'b111 : n5534;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5548 = n5499 ? 1'b0 : n5537;
  /*# upstream/rtl/T80/T80_MCode.vhd:1722:33 */
  assign n5551 = n5499 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:25 */
  assign n5553 = ir == 8'b10000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:40 */
  assign n5555 = ir == 8'b10000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:40 */
  assign n5556 = n5553 | n5555;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:51 */
  assign n5558 = ir == 8'b10000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:51 */
  assign n5559 = n5556 | n5558;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:62 */
  assign n5561 = ir == 8'b10000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:62 */
  assign n5562 = n5559 | n5561;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:73 */
  assign n5564 = ir == 8'b10000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:73 */
  assign n5565 = n5562 | n5564;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:84 */
  assign n5567 = ir == 8'b10000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:84 */
  assign n5568 = n5565 | n5567;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:95 */
  assign n5570 = ir == 8'b10000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1713:95 */
  assign n5571 = n5568 | n5570;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:33 */
  assign n5573 = ir == 8'b10001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:33 */
  assign n5574 = n5571 | n5573;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:44 */
  assign n5576 = ir == 8'b10001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:44 */
  assign n5577 = n5574 | n5576;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:55 */
  assign n5579 = ir == 8'b10001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:55 */
  assign n5580 = n5577 | n5579;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:66 */
  assign n5582 = ir == 8'b10001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:66 */
  assign n5583 = n5580 | n5582;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:77 */
  assign n5585 = ir == 8'b10001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:77 */
  assign n5586 = n5583 | n5585;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:88 */
  assign n5588 = ir == 8'b10001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:88 */
  assign n5589 = n5586 | n5588;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:99 */
  assign n5591 = ir == 8'b10001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1714:99 */
  assign n5592 = n5589 | n5591;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:33 */
  assign n5594 = ir == 8'b10010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:33 */
  assign n5595 = n5592 | n5594;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:44 */
  assign n5597 = ir == 8'b10010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:44 */
  assign n5598 = n5595 | n5597;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:55 */
  assign n5600 = ir == 8'b10010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:55 */
  assign n5601 = n5598 | n5600;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:66 */
  assign n5603 = ir == 8'b10010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:66 */
  assign n5604 = n5601 | n5603;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:77 */
  assign n5606 = ir == 8'b10010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:77 */
  assign n5607 = n5604 | n5606;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:88 */
  assign n5609 = ir == 8'b10010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:88 */
  assign n5610 = n5607 | n5609;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:99 */
  assign n5612 = ir == 8'b10010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1715:99 */
  assign n5613 = n5610 | n5612;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:33 */
  assign n5615 = ir == 8'b10011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:33 */
  assign n5616 = n5613 | n5615;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:44 */
  assign n5618 = ir == 8'b10011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:44 */
  assign n5619 = n5616 | n5618;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:55 */
  assign n5621 = ir == 8'b10011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:55 */
  assign n5622 = n5619 | n5621;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:66 */
  assign n5624 = ir == 8'b10011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:66 */
  assign n5625 = n5622 | n5624;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:77 */
  assign n5627 = ir == 8'b10011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:77 */
  assign n5628 = n5625 | n5627;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:88 */
  assign n5630 = ir == 8'b10011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:88 */
  assign n5631 = n5628 | n5630;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:99 */
  assign n5633 = ir == 8'b10011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1716:99 */
  assign n5634 = n5631 | n5633;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:33 */
  assign n5636 = ir == 8'b10100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:33 */
  assign n5637 = n5634 | n5636;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:44 */
  assign n5639 = ir == 8'b10100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:44 */
  assign n5640 = n5637 | n5639;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:55 */
  assign n5642 = ir == 8'b10100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:55 */
  assign n5643 = n5640 | n5642;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:66 */
  assign n5645 = ir == 8'b10100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:66 */
  assign n5646 = n5643 | n5645;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:77 */
  assign n5648 = ir == 8'b10100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:77 */
  assign n5649 = n5646 | n5648;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:88 */
  assign n5651 = ir == 8'b10100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:88 */
  assign n5652 = n5649 | n5651;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:99 */
  assign n5654 = ir == 8'b10100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1717:99 */
  assign n5655 = n5652 | n5654;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:33 */
  assign n5657 = ir == 8'b10101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:33 */
  assign n5658 = n5655 | n5657;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:44 */
  assign n5660 = ir == 8'b10101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:44 */
  assign n5661 = n5658 | n5660;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:55 */
  assign n5663 = ir == 8'b10101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:55 */
  assign n5664 = n5661 | n5663;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:66 */
  assign n5666 = ir == 8'b10101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:66 */
  assign n5667 = n5664 | n5666;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:77 */
  assign n5669 = ir == 8'b10101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:77 */
  assign n5670 = n5667 | n5669;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:88 */
  assign n5672 = ir == 8'b10101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:88 */
  assign n5673 = n5670 | n5672;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:99 */
  assign n5675 = ir == 8'b10101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1718:99 */
  assign n5676 = n5673 | n5675;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:33 */
  assign n5678 = ir == 8'b10110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:33 */
  assign n5679 = n5676 | n5678;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:44 */
  assign n5681 = ir == 8'b10110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:44 */
  assign n5682 = n5679 | n5681;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:55 */
  assign n5684 = ir == 8'b10110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:55 */
  assign n5685 = n5682 | n5684;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:66 */
  assign n5687 = ir == 8'b10110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:66 */
  assign n5688 = n5685 | n5687;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:77 */
  assign n5690 = ir == 8'b10110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:77 */
  assign n5691 = n5688 | n5690;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:88 */
  assign n5693 = ir == 8'b10110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:88 */
  assign n5694 = n5691 | n5693;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:99 */
  assign n5696 = ir == 8'b10110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1719:99 */
  assign n5697 = n5694 | n5696;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:33 */
  assign n5699 = ir == 8'b10111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:33 */
  assign n5700 = n5697 | n5699;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:44 */
  assign n5702 = ir == 8'b10111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:44 */
  assign n5703 = n5700 | n5702;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:55 */
  assign n5705 = ir == 8'b10111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:55 */
  assign n5706 = n5703 | n5705;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:66 */
  assign n5708 = ir == 8'b10111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:66 */
  assign n5709 = n5706 | n5708;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:77 */
  assign n5711 = ir == 8'b10111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:77 */
  assign n5712 = n5709 | n5711;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:88 */
  assign n5714 = ir == 8'b10111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:88 */
  assign n5715 = n5712 | n5714;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:99 */
  assign n5717 = ir == 8'b10111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1720:99 */
  assign n5718 = n5715 | n5717;
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:38 */
  assign n5719 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1751:33 */
  assign n5721 = n5719 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1751:40 */
  assign n5723 = n5719 == 31'b0000000000000000000000000000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1751:40 */
  assign n5724 = n5721 | n5723;
  /*# upstream/rtl/T80/T80_MCode.vhd:1753:33 */
  assign n5726 = n5719 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1759:33 */
  assign n5728 = n5719 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  assign n5729 = {n5728, n5726, n5724};
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5731 = n2482;
      3'b010: n5731 = 3'b100;
      3'b001: n5731 = n2482;
      default: n5731 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5734 = 1'b0;
      3'b010: n5734 = 1'b1;
      3'b001: n5734 = 1'b0;
      default: n5734 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5736 = n2485;
      3'b010: n5736 = 4'b1011;
      3'b001: n5736 = n2485;
      default: n5736 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5739 = 1'b0;
      3'b010: n5739 = 1'b1;
      3'b001: n5739 = 1'b0;
      default: n5739 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5743 = 3'b111;
      3'b010: n5743 = 3'b010;
      3'b001: n5743 = 3'b010;
      default: n5743 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1750:33 */
  always @*
    case (n5729)
      3'b100: n5746 = 1'b1;
      3'b010: n5746 = 1'b0;
      3'b001: n5746 = 1'b0;
      default: n5746 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:25 */
  assign n5748 = ir == 8'b10000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:40 */
  assign n5750 = ir == 8'b10001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:40 */
  assign n5751 = n5748 | n5750;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:51 */
  assign n5753 = ir == 8'b10010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:51 */
  assign n5754 = n5751 | n5753;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:62 */
  assign n5756 = ir == 8'b10011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:62 */
  assign n5757 = n5754 | n5756;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:73 */
  assign n5759 = ir == 8'b10100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:73 */
  assign n5760 = n5757 | n5759;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:84 */
  assign n5762 = ir == 8'b10101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:84 */
  assign n5763 = n5760 | n5762;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:95 */
  assign n5765 = ir == 8'b10110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:95 */
  assign n5766 = n5763 | n5765;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:106 */
  assign n5768 = ir == 8'b10111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1747:106 */
  assign n5769 = n5766 | n5768;
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  assign n5770 = {n5769, n5718, n5497, n5446, n5225, n5186, n4984, n4933};
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5776 = 3'b011;
      8'b01000000: n5776 = n5540;
      8'b00100000: n5776 = 3'b011;
      8'b00010000: n5776 = n5268;
      8'b00001000: n5776 = 3'b010;
      8'b00000100: n5776 = n5011;
      8'b00000010: n5776 = 3'b011;
      8'b00000001: n5776 = n4755;
      default: n5776 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5778 = n5731;
      8'b01000000: n5778 = n5541;
      8'b00100000: n5778 = n5459;
      8'b00010000: n5778 = n5269;
      8'b00001000: n5778 = n5197;
      8'b00000100: n5778 = n5012;
      8'b00000010: n5778 = n4946;
      8'b00000001: n5778 = n4756;
      default: n5778 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5781 = n5734;
      8'b01000000: n5781 = n5542;
      8'b00100000: n5781 = n5462;
      8'b00010000: n5781 = n5270;
      8'b00001000: n5781 = 1'b0;
      8'b00000100: n5781 = 1'b0;
      8'b00000010: n5781 = n4949;
      8'b00000001: n5781 = n4757;
      default: n5781 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5783 = n4712;
      8'b01000000: n5783 = n4712;
      8'b00100000: n5783 = n4712;
      8'b00010000: n5783 = n4712;
      8'b00001000: n5783 = n4712;
      8'b00000100: n5783 = n4990;
      8'b00000010: n5783 = n4712;
      8'b00000001: n5783 = n4712;
      default: n5783 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5785 = n5736;
      8'b01000000: n5785 = n5543;
      8'b00100000: n5785 = n5464;
      8'b00010000: n5785 = n5271;
      8'b00001000: n5785 = n5199;
      8'b00000100: n5785 = n5014;
      8'b00000010: n5785 = n4951;
      8'b00000001: n5785 = n4758;
      default: n5785 = 4'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5788 = n5739;
      8'b01000000: n5788 = n5544;
      8'b00100000: n5788 = n5467;
      8'b00010000: n5788 = n5272;
      8'b00001000: n5788 = 1'b0;
      8'b00000100: n5788 = 1'b0;
      8'b00000010: n5788 = n4954;
      8'b00000001: n5788 = n4759;
      default: n5788 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5790 = n5743;
      8'b01000000: n5790 = n5546;
      8'b00100000: n5790 = n5471;
      8'b00010000: n5790 = n5274;
      8'b00001000: n5790 = n5202;
      8'b00000100: n5790 = n5016;
      8'b00000010: n5790 = n4958;
      8'b00000001: n5790 = n4761;
      default: n5790 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5793 = n5746;
      8'b01000000: n5793 = n5548;
      8'b00100000: n5793 = n5474;
      8'b00010000: n5793 = n5276;
      8'b00001000: n5793 = 1'b0;
      8'b00000100: n5793 = 1'b0;
      8'b00000010: n5793 = n4961;
      8'b00000001: n5793 = n4763;
      default: n5793 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  always @*
    case (n5770)
      8'b10000000: n5796 = 1'b0;
      8'b01000000: n5796 = n5551;
      8'b00100000: n5796 = 1'b0;
      8'b00010000: n5796 = n5279;
      8'b00001000: n5796 = 1'b0;
      8'b00000100: n5796 = n5019;
      8'b00000010: n5796 = 1'b0;
      8'b00000001: n5796 = n4766;
      default: n5796 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1548:17 */
  assign n5798 = iset == 2'b01;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:25 */
  assign n5800 = ir == 8'b00000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:40 */
  assign n5802 = ir == 8'b00000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:40 */
  assign n5803 = n5800 | n5802;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:51 */
  assign n5805 = ir == 8'b00000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:51 */
  assign n5806 = n5803 | n5805;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:62 */
  assign n5808 = ir == 8'b00000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:62 */
  assign n5809 = n5806 | n5808;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:73 */
  assign n5811 = ir == 8'b00000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:73 */
  assign n5812 = n5809 | n5811;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:84 */
  assign n5814 = ir == 8'b00000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:84 */
  assign n5815 = n5812 | n5814;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:95 */
  assign n5817 = ir == 8'b00000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:95 */
  assign n5818 = n5815 | n5817;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:106 */
  assign n5820 = ir == 8'b00000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1774:106 */
  assign n5821 = n5818 | n5820;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:33 */
  assign n5823 = ir == 8'b00001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:33 */
  assign n5824 = n5821 | n5823;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:44 */
  assign n5826 = ir == 8'b00001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:44 */
  assign n5827 = n5824 | n5826;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:55 */
  assign n5829 = ir == 8'b00001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:55 */
  assign n5830 = n5827 | n5829;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:66 */
  assign n5832 = ir == 8'b00001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:66 */
  assign n5833 = n5830 | n5832;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:77 */
  assign n5835 = ir == 8'b00001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:77 */
  assign n5836 = n5833 | n5835;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:88 */
  assign n5838 = ir == 8'b00001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:88 */
  assign n5839 = n5836 | n5838;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:99 */
  assign n5841 = ir == 8'b00001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:99 */
  assign n5842 = n5839 | n5841;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:110 */
  assign n5844 = ir == 8'b00001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1775:110 */
  assign n5845 = n5842 | n5844;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:33 */
  assign n5847 = ir == 8'b00010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:33 */
  assign n5848 = n5845 | n5847;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:44 */
  assign n5850 = ir == 8'b00010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:44 */
  assign n5851 = n5848 | n5850;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:55 */
  assign n5853 = ir == 8'b00010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:55 */
  assign n5854 = n5851 | n5853;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:66 */
  assign n5856 = ir == 8'b00010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:66 */
  assign n5857 = n5854 | n5856;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:77 */
  assign n5859 = ir == 8'b00010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:77 */
  assign n5860 = n5857 | n5859;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:88 */
  assign n5862 = ir == 8'b00010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:88 */
  assign n5863 = n5860 | n5862;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:99 */
  assign n5865 = ir == 8'b00010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:99 */
  assign n5866 = n5863 | n5865;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:110 */
  assign n5868 = ir == 8'b00010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1776:110 */
  assign n5869 = n5866 | n5868;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:33 */
  assign n5871 = ir == 8'b00011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:33 */
  assign n5872 = n5869 | n5871;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:44 */
  assign n5874 = ir == 8'b00011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:44 */
  assign n5875 = n5872 | n5874;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:55 */
  assign n5877 = ir == 8'b00011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:55 */
  assign n5878 = n5875 | n5877;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:66 */
  assign n5880 = ir == 8'b00011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:66 */
  assign n5881 = n5878 | n5880;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:77 */
  assign n5883 = ir == 8'b00011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:77 */
  assign n5884 = n5881 | n5883;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:88 */
  assign n5886 = ir == 8'b00011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:88 */
  assign n5887 = n5884 | n5886;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:99 */
  assign n5889 = ir == 8'b00011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:99 */
  assign n5890 = n5887 | n5889;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:110 */
  assign n5892 = ir == 8'b00011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1777:110 */
  assign n5893 = n5890 | n5892;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:33 */
  assign n5895 = ir == 8'b00100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:33 */
  assign n5896 = n5893 | n5895;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:44 */
  assign n5898 = ir == 8'b00100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:44 */
  assign n5899 = n5896 | n5898;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:55 */
  assign n5901 = ir == 8'b00100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:55 */
  assign n5902 = n5899 | n5901;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:66 */
  assign n5904 = ir == 8'b00100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:66 */
  assign n5905 = n5902 | n5904;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:77 */
  assign n5907 = ir == 8'b00100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:77 */
  assign n5908 = n5905 | n5907;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:88 */
  assign n5910 = ir == 8'b00100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:88 */
  assign n5911 = n5908 | n5910;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:99 */
  assign n5913 = ir == 8'b00100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:99 */
  assign n5914 = n5911 | n5913;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:110 */
  assign n5916 = ir == 8'b00100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1778:110 */
  assign n5917 = n5914 | n5916;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:33 */
  assign n5919 = ir == 8'b00101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:33 */
  assign n5920 = n5917 | n5919;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:44 */
  assign n5922 = ir == 8'b00101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:44 */
  assign n5923 = n5920 | n5922;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:55 */
  assign n5925 = ir == 8'b00101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:55 */
  assign n5926 = n5923 | n5925;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:66 */
  assign n5928 = ir == 8'b00101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:66 */
  assign n5929 = n5926 | n5928;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:77 */
  assign n5931 = ir == 8'b00101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:77 */
  assign n5932 = n5929 | n5931;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:88 */
  assign n5934 = ir == 8'b00101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:88 */
  assign n5935 = n5932 | n5934;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:99 */
  assign n5937 = ir == 8'b00101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:99 */
  assign n5938 = n5935 | n5937;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:110 */
  assign n5940 = ir == 8'b00101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1779:110 */
  assign n5941 = n5938 | n5940;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:33 */
  assign n5943 = ir == 8'b00110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:33 */
  assign n5944 = n5941 | n5943;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:44 */
  assign n5946 = ir == 8'b00110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:44 */
  assign n5947 = n5944 | n5946;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:55 */
  assign n5949 = ir == 8'b00110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:55 */
  assign n5950 = n5947 | n5949;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:66 */
  assign n5952 = ir == 8'b00110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:66 */
  assign n5953 = n5950 | n5952;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:77 */
  assign n5955 = ir == 8'b00110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:77 */
  assign n5956 = n5953 | n5955;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:88 */
  assign n5958 = ir == 8'b00110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:88 */
  assign n5959 = n5956 | n5958;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:99 */
  assign n5961 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:99 */
  assign n5962 = n5959 | n5961;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:110 */
  assign n5964 = ir == 8'b00110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1780:110 */
  assign n5965 = n5962 | n5964;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:33 */
  assign n5967 = ir == 8'b00111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:33 */
  assign n5968 = n5965 | n5967;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:44 */
  assign n5970 = ir == 8'b00111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:44 */
  assign n5971 = n5968 | n5970;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:55 */
  assign n5973 = ir == 8'b00111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:55 */
  assign n5974 = n5971 | n5973;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:66 */
  assign n5976 = ir == 8'b00111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:66 */
  assign n5977 = n5974 | n5976;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:77 */
  assign n5979 = ir == 8'b00111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:77 */
  assign n5980 = n5977 | n5979;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:88 */
  assign n5982 = ir == 8'b00111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:88 */
  assign n5983 = n5980 | n5982;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:99 */
  assign n5985 = ir == 8'b00111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:99 */
  assign n5986 = n5983 | n5985;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:110 */
  assign n5988 = ir == 8'b00111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1781:110 */
  assign n5989 = n5986 | n5988;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:33 */
  assign n5991 = ir == 8'b10000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:33 */
  assign n5992 = n5989 | n5991;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:44 */
  assign n5994 = ir == 8'b10000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:44 */
  assign n5995 = n5992 | n5994;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:55 */
  assign n5997 = ir == 8'b10000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:55 */
  assign n5998 = n5995 | n5997;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:66 */
  assign n6000 = ir == 8'b10000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:66 */
  assign n6001 = n5998 | n6000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:77 */
  assign n6003 = ir == 8'b10000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:77 */
  assign n6004 = n6001 | n6003;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:88 */
  assign n6006 = ir == 8'b10000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:88 */
  assign n6007 = n6004 | n6006;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:99 */
  assign n6009 = ir == 8'b10000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:99 */
  assign n6010 = n6007 | n6009;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:110 */
  assign n6012 = ir == 8'b10000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1784:110 */
  assign n6013 = n6010 | n6012;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:33 */
  assign n6015 = ir == 8'b10001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:33 */
  assign n6016 = n6013 | n6015;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:44 */
  assign n6018 = ir == 8'b10001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:44 */
  assign n6019 = n6016 | n6018;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:55 */
  assign n6021 = ir == 8'b10001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:55 */
  assign n6022 = n6019 | n6021;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:66 */
  assign n6024 = ir == 8'b10001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:66 */
  assign n6025 = n6022 | n6024;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:77 */
  assign n6027 = ir == 8'b10001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:77 */
  assign n6028 = n6025 | n6027;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:88 */
  assign n6030 = ir == 8'b10001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:88 */
  assign n6031 = n6028 | n6030;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:99 */
  assign n6033 = ir == 8'b10001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:99 */
  assign n6034 = n6031 | n6033;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:110 */
  assign n6036 = ir == 8'b10001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1785:110 */
  assign n6037 = n6034 | n6036;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:33 */
  assign n6039 = ir == 8'b10010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:33 */
  assign n6040 = n6037 | n6039;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:44 */
  assign n6042 = ir == 8'b10010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:44 */
  assign n6043 = n6040 | n6042;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:55 */
  assign n6045 = ir == 8'b10010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:55 */
  assign n6046 = n6043 | n6045;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:66 */
  assign n6048 = ir == 8'b10010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:66 */
  assign n6049 = n6046 | n6048;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:77 */
  assign n6051 = ir == 8'b10010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:77 */
  assign n6052 = n6049 | n6051;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:88 */
  assign n6054 = ir == 8'b10010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:88 */
  assign n6055 = n6052 | n6054;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:99 */
  assign n6057 = ir == 8'b10010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:99 */
  assign n6058 = n6055 | n6057;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:110 */
  assign n6060 = ir == 8'b10010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1786:110 */
  assign n6061 = n6058 | n6060;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:33 */
  assign n6063 = ir == 8'b10011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:33 */
  assign n6064 = n6061 | n6063;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:44 */
  assign n6066 = ir == 8'b10011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:44 */
  assign n6067 = n6064 | n6066;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:55 */
  assign n6069 = ir == 8'b10011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:55 */
  assign n6070 = n6067 | n6069;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:66 */
  assign n6072 = ir == 8'b10011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:66 */
  assign n6073 = n6070 | n6072;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:77 */
  assign n6075 = ir == 8'b10011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:77 */
  assign n6076 = n6073 | n6075;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:88 */
  assign n6078 = ir == 8'b10011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:88 */
  assign n6079 = n6076 | n6078;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:99 */
  assign n6081 = ir == 8'b10011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:99 */
  assign n6082 = n6079 | n6081;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:110 */
  assign n6084 = ir == 8'b10011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1787:110 */
  assign n6085 = n6082 | n6084;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:33 */
  assign n6087 = ir == 8'b10100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:33 */
  assign n6088 = n6085 | n6087;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:88 */
  assign n6090 = ir == 8'b10100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:88 */
  assign n6091 = n6088 | n6090;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:99 */
  assign n6093 = ir == 8'b10100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:99 */
  assign n6094 = n6091 | n6093;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:110 */
  assign n6096 = ir == 8'b10100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1788:110 */
  assign n6097 = n6094 | n6096;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:33 */
  assign n6099 = ir == 8'b10101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:33 */
  assign n6100 = n6097 | n6099;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:88 */
  assign n6102 = ir == 8'b10101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:88 */
  assign n6103 = n6100 | n6102;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:99 */
  assign n6105 = ir == 8'b10101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:99 */
  assign n6106 = n6103 | n6105;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:110 */
  assign n6108 = ir == 8'b10101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1789:110 */
  assign n6109 = n6106 | n6108;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:33 */
  assign n6111 = ir == 8'b10110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:33 */
  assign n6112 = n6109 | n6111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:88 */
  assign n6114 = ir == 8'b10110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:88 */
  assign n6115 = n6112 | n6114;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:99 */
  assign n6117 = ir == 8'b10110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:99 */
  assign n6118 = n6115 | n6117;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:110 */
  assign n6120 = ir == 8'b10110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1790:110 */
  assign n6121 = n6118 | n6120;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:33 */
  assign n6123 = ir == 8'b10111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:33 */
  assign n6124 = n6121 | n6123;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:88 */
  assign n6126 = ir == 8'b10111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:88 */
  assign n6127 = n6124 | n6126;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:99 */
  assign n6129 = ir == 8'b10111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:99 */
  assign n6130 = n6127 | n6129;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:110 */
  assign n6132 = ir == 8'b10111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1791:110 */
  assign n6133 = n6130 | n6132;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:33 */
  assign n6135 = ir == 8'b11000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:33 */
  assign n6136 = n6133 | n6135;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:44 */
  assign n6138 = ir == 8'b11000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:44 */
  assign n6139 = n6136 | n6138;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:77 */
  assign n6141 = ir == 8'b11000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:77 */
  assign n6142 = n6139 | n6141;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:88 */
  assign n6144 = ir == 8'b11000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:88 */
  assign n6145 = n6142 | n6144;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:99 */
  assign n6147 = ir == 8'b11000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:99 */
  assign n6148 = n6145 | n6147;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:110 */
  assign n6150 = ir == 8'b11000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1792:110 */
  assign n6151 = n6148 | n6150;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:33 */
  assign n6153 = ir == 8'b11001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:33 */
  assign n6154 = n6151 | n6153;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:44 */
  assign n6156 = ir == 8'b11001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:44 */
  assign n6157 = n6154 | n6156;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:66 */
  assign n6159 = ir == 8'b11001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:66 */
  assign n6160 = n6157 | n6159;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:77 */
  assign n6162 = ir == 8'b11001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:77 */
  assign n6163 = n6160 | n6162;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:88 */
  assign n6165 = ir == 8'b11001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:88 */
  assign n6166 = n6163 | n6165;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:99 */
  assign n6168 = ir == 8'b11001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:99 */
  assign n6169 = n6166 | n6168;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:110 */
  assign n6171 = ir == 8'b11001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1793:110 */
  assign n6172 = n6169 | n6171;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:33 */
  assign n6174 = ir == 8'b11010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:33 */
  assign n6175 = n6172 | n6174;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:44 */
  assign n6177 = ir == 8'b11010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:44 */
  assign n6178 = n6175 | n6177;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:66 */
  assign n6180 = ir == 8'b11010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:66 */
  assign n6181 = n6178 | n6180;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:77 */
  assign n6183 = ir == 8'b11010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:77 */
  assign n6184 = n6181 | n6183;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:88 */
  assign n6186 = ir == 8'b11010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:88 */
  assign n6187 = n6184 | n6186;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:99 */
  assign n6189 = ir == 8'b11010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:99 */
  assign n6190 = n6187 | n6189;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:110 */
  assign n6192 = ir == 8'b11010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1794:110 */
  assign n6193 = n6190 | n6192;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:33 */
  assign n6195 = ir == 8'b11011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:33 */
  assign n6196 = n6193 | n6195;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:44 */
  assign n6198 = ir == 8'b11011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:44 */
  assign n6199 = n6196 | n6198;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:66 */
  assign n6201 = ir == 8'b11011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:66 */
  assign n6202 = n6199 | n6201;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:77 */
  assign n6204 = ir == 8'b11011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:77 */
  assign n6205 = n6202 | n6204;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:88 */
  assign n6207 = ir == 8'b11011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:88 */
  assign n6208 = n6205 | n6207;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:99 */
  assign n6210 = ir == 8'b11011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:99 */
  assign n6211 = n6208 | n6210;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:110 */
  assign n6213 = ir == 8'b11011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1795:110 */
  assign n6214 = n6211 | n6213;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:33 */
  assign n6216 = ir == 8'b11100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:33 */
  assign n6217 = n6214 | n6216;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:44 */
  assign n6219 = ir == 8'b11100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:44 */
  assign n6220 = n6217 | n6219;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:55 */
  assign n6222 = ir == 8'b11100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:55 */
  assign n6223 = n6220 | n6222;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:66 */
  assign n6225 = ir == 8'b11100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:66 */
  assign n6226 = n6223 | n6225;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:77 */
  assign n6228 = ir == 8'b11100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:77 */
  assign n6229 = n6226 | n6228;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:88 */
  assign n6231 = ir == 8'b11100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:88 */
  assign n6232 = n6229 | n6231;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:99 */
  assign n6234 = ir == 8'b11100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:99 */
  assign n6235 = n6232 | n6234;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:110 */
  assign n6237 = ir == 8'b11100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1796:110 */
  assign n6238 = n6235 | n6237;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:33 */
  assign n6240 = ir == 8'b11101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:33 */
  assign n6241 = n6238 | n6240;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:44 */
  assign n6243 = ir == 8'b11101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:44 */
  assign n6244 = n6241 | n6243;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:55 */
  assign n6246 = ir == 8'b11101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:55 */
  assign n6247 = n6244 | n6246;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:66 */
  assign n6249 = ir == 8'b11101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:66 */
  assign n6250 = n6247 | n6249;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:77 */
  assign n6252 = ir == 8'b11101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:77 */
  assign n6253 = n6250 | n6252;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:88 */
  assign n6255 = ir == 8'b11101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:88 */
  assign n6256 = n6253 | n6255;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:99 */
  assign n6258 = ir == 8'b11101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:99 */
  assign n6259 = n6256 | n6258;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:110 */
  assign n6261 = ir == 8'b11101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1797:110 */
  assign n6262 = n6259 | n6261;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:33 */
  assign n6264 = ir == 8'b11110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:33 */
  assign n6265 = n6262 | n6264;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:44 */
  assign n6267 = ir == 8'b11110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:44 */
  assign n6268 = n6265 | n6267;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:55 */
  assign n6270 = ir == 8'b11110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:55 */
  assign n6271 = n6268 | n6270;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:77 */
  assign n6273 = ir == 8'b11110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:77 */
  assign n6274 = n6271 | n6273;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:88 */
  assign n6276 = ir == 8'b11110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:88 */
  assign n6277 = n6274 | n6276;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:99 */
  assign n6279 = ir == 8'b11110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:99 */
  assign n6280 = n6277 | n6279;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:110 */
  assign n6282 = ir == 8'b11110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1798:110 */
  assign n6283 = n6280 | n6282;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:33 */
  assign n6285 = ir == 8'b11111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:33 */
  assign n6286 = n6283 | n6285;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:44 */
  assign n6288 = ir == 8'b11111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:44 */
  assign n6289 = n6286 | n6288;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:55 */
  assign n6291 = ir == 8'b11111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:55 */
  assign n6292 = n6289 | n6291;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:66 */
  assign n6294 = ir == 8'b11111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:66 */
  assign n6295 = n6292 | n6294;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:77 */
  assign n6297 = ir == 8'b11111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:77 */
  assign n6298 = n6295 | n6297;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:88 */
  assign n6300 = ir == 8'b11111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:88 */
  assign n6301 = n6298 | n6300;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:99 */
  assign n6303 = ir == 8'b11111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:99 */
  assign n6304 = n6301 | n6303;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:110 */
  assign n6306 = ir == 8'b11111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1799:110 */
  assign n6307 = n6304 | n6306;
  /*# upstream/rtl/T80/T80_MCode.vhd:1801:25 */
  assign n6309 = ir == 8'b01110111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1801:40 */
  assign n6311 = ir == 8'b01111111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1801:40 */
  assign n6312 = n6309 | n6311;
  /*# upstream/rtl/T80/T80_MCode.vhd:1805:25 */
  assign n6314 = ir == 8'b01010111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1809:25 */
  assign n6316 = ir == 8'b01011111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1813:25 */
  assign n6318 = ir == 8'b01000111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1817:25 */
  assign n6320 = ir == 8'b01001111;
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:38 */
  assign n6321 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1826:33 */
  assign n6323 = n6321 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1829:33 */
  assign n6325 = n6321 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1835:46 */
  assign n6326 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1835:59 */
  assign n6328 = n6326 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:1838:78 */
  assign n6329 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1835:41 */
  assign n6331 = {n6329, 1'b1};
  /*# upstream/rtl/T80/T80_MCode.vhd:1835:41 */
  assign n6333 = n6328 ? 3'b000 : n6331;
  /*# upstream/rtl/T80/T80_MCode.vhd:1835:41 */
  assign n6336 = n6328 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1833:33 */
  assign n6338 = n6321 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1845:46 */
  assign n6339 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1845:59 */
  assign n6341 = n6339 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:1848:78 */
  assign n6342 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1845:41 */
  assign n6344 = {n6342, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:1845:41 */
  assign n6346 = n6341 ? 3'b001 : n6344;
  /*# upstream/rtl/T80/T80_MCode.vhd:1845:41 */
  assign n6349 = n6341 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:1843:33 */
  assign n6351 = n6321 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  assign n6352 = {n6351, n6338, n6325, n6323};
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6356 = 1'b0;
      4'b0100: n6356 = 1'b0;
      4'b0010: n6356 = 1'b1;
      4'b0001: n6356 = 1'b1;
      default: n6356 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6359 = 1'b0;
      4'b0100: n6359 = 1'b1;
      4'b0010: n6359 = 1'b0;
      4'b0001: n6359 = 1'b0;
      default: n6359 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6363 = 1'b1;
      4'b0100: n6363 = 1'b1;
      4'b0010: n6363 = 1'b0;
      4'b0001: n6363 = 1'b0;
      default: n6363 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6365 = n6346;
      4'b0100: n6365 = n6333;
      4'b0010: n6365 = 3'b000;
      4'b0001: n6365 = 3'b000;
      default: n6365 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6367 = n6349;
      4'b0100: n6367 = n6336;
      4'b0010: n6367 = 1'b0;
      4'b0001: n6367 = 1'b0;
      default: n6367 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6371 = 3'b111;
      4'b0100: n6371 = 3'b110;
      4'b0010: n6371 = 3'b110;
      4'b0001: n6371 = 3'b111;
      default: n6371 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6374 = 1'b0;
      4'b0100: n6374 = 1'b0;
      4'b0010: n6374 = 1'b0;
      4'b0001: n6374 = 1'b1;
      default: n6374 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1825:33 */
  always @*
    case (n6352)
      4'b1000: n6377 = 1'b0;
      4'b0100: n6377 = 1'b0;
      4'b0010: n6377 = 1'b1;
      4'b0001: n6377 = 1'b0;
      default: n6377 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:25 */
  assign n6379 = ir == 8'b01001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:40 */
  assign n6381 = ir == 8'b01011011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:40 */
  assign n6382 = n6379 | n6381;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:51 */
  assign n6384 = ir == 8'b01101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:51 */
  assign n6385 = n6382 | n6384;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:62 */
  assign n6387 = ir == 8'b01111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1822:62 */
  assign n6388 = n6385 | n6387;
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:38 */
  assign n6389 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1857:33 */
  assign n6391 = n6389 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1864:46 */
  assign n6392 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1864:59 */
  assign n6394 = n6392 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:1867:78 */
  assign n6395 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1864:41 */
  assign n6398 = {1'b0, n6395, 1'b1};
  /*# upstream/rtl/T80/T80_MCode.vhd:1864:41 */
  assign n6400 = n6394 ? 4'b1000 : n6398;
  /*# upstream/rtl/T80/T80_MCode.vhd:1860:33 */
  assign n6402 = n6389 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1875:46 */
  assign n6403 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1875:59 */
  assign n6405 = n6403 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:1878:78 */
  assign n6406 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1875:41 */
  assign n6409 = {1'b0, n6406, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:1875:41 */
  assign n6411 = n6405 ? 4'b1001 : n6409;
  /*# upstream/rtl/T80/T80_MCode.vhd:1871:33 */
  assign n6413 = n6389 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1882:33 */
  assign n6415 = n6389 == 31'b0000000000000000000000000000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  assign n6416 = {n6415, n6413, n6402, n6391};
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6420 = 1'b0;
      4'b0100: n6420 = 1'b0;
      4'b0010: n6420 = 1'b1;
      4'b0001: n6420 = 1'b1;
      default: n6420 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6423 = 1'b0;
      4'b0100: n6423 = 1'b1;
      4'b0010: n6423 = 1'b0;
      4'b0001: n6423 = 1'b0;
      default: n6423 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6425 = 4'b0000;
      4'b0100: n6425 = n6411;
      4'b0010: n6425 = n6400;
      4'b0001: n6425 = 4'b0000;
      default: n6425 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6429 = 3'b111;
      4'b0100: n6429 = 3'b110;
      4'b0010: n6429 = 3'b110;
      4'b0001: n6429 = 3'b111;
      default: n6429 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6432 = 1'b0;
      4'b0100: n6432 = 1'b0;
      4'b0010: n6432 = 1'b0;
      4'b0001: n6432 = 1'b1;
      default: n6432 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6435 = 1'b0;
      4'b0100: n6435 = 1'b0;
      4'b0010: n6435 = 1'b1;
      4'b0001: n6435 = 1'b0;
      default: n6435 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  always @*
    case (n6416)
      4'b1000: n6439 = 1'b1;
      4'b0100: n6439 = 1'b1;
      4'b0010: n6439 = 1'b0;
      4'b0001: n6439 = 1'b0;
      default: n6439 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:25 */
  assign n6441 = ir == 8'b01000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:40 */
  assign n6443 = ir == 8'b01010011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:40 */
  assign n6444 = n6441 | n6443;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:51 */
  assign n6446 = ir == 8'b01100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:51 */
  assign n6447 = n6444 | n6446;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:62 */
  assign n6449 = ir == 8'b01110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1853:62 */
  assign n6450 = n6447 | n6449;
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:38 */
  assign n6451 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1890:33 */
  assign n6453 = n6451 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1898:46 */
  assign n6455 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1898:50 */
  assign n6456 = ~n6455;
  /*# upstream/rtl/T80/T80_MCode.vhd:1898:41 */
  assign n6459 = n6456 ? 4'b0110 : 4'b1110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1893:33 */
  assign n6461 = n6451 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1907:46 */
  assign n6462 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1907:50 */
  assign n6463 = ~n6462;
  /*# upstream/rtl/T80/T80_MCode.vhd:1907:41 */
  assign n6466 = n6463 ? 4'b0101 : 4'b1101;
  /*# upstream/rtl/T80/T80_MCode.vhd:1903:33 */
  assign n6468 = n6451 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1913:33 */
  assign n6470 = n6451 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n6471 = {n6470, n6468, n6461, n6453};
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6474 = 3'b101;
      4'b0100: n6474 = 3'b101;
      4'b0010: n6474 = n2482;
      4'b0001: n6474 = n2482;
      default: n6474 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6477 = 4'b0000;
      4'b0100: n6477 = n6466;
      4'b0010: n6477 = n6459;
      4'b0001: n6477 = 4'b1100;
      default: n6477 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6479 = 3'b000;
      4'b0100: n6479 = 3'b000;
      4'b0010: n6479 = 3'b111;
      4'b0001: n6479 = 3'b000;
      default: n6479 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6482 = 4'b0000;
      4'b0100: n6482 = 4'b0000;
      4'b0010: n6482 = 4'b0110;
      4'b0001: n6482 = 4'b0000;
      default: n6482 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6484 = n2485;
      4'b0100: n6484 = n2485;
      4'b0010: n6484 = 4'b0000;
      4'b0001: n6484 = n2485;
      default: n6484 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6488 = 3'b111;
      4'b0100: n6488 = 3'b111;
      4'b0010: n6488 = 3'b001;
      4'b0001: n6488 = 3'b010;
      default: n6488 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6491 = 1'b0;
      4'b0100: n6491 = 1'b1;
      4'b0010: n6491 = 1'b0;
      4'b0001: n6491 = 1'b0;
      default: n6491 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6494 = 1'b1;
      4'b0100: n6494 = 1'b0;
      4'b0010: n6494 = 1'b0;
      4'b0001: n6494 = 1'b0;
      default: n6494 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6497 = 1'b0;
      4'b0100: n6497 = 1'b1;
      4'b0010: n6497 = 1'b0;
      4'b0001: n6497 = 1'b0;
      default: n6497 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  always @*
    case (n6471)
      4'b1000: n6500 = 1'b0;
      4'b0100: n6500 = 1'b1;
      4'b0010: n6500 = 1'b0;
      4'b0001: n6500 = 1'b0;
      default: n6500 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:25 */
  assign n6502 = ir == 8'b10100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:41 */
  assign n6504 = ir == 8'b10101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:41 */
  assign n6505 = n6502 | n6504;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:54 */
  assign n6507 = ir == 8'b10110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:54 */
  assign n6508 = n6505 | n6507;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:67 */
  assign n6510 = ir == 8'b10111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1886:67 */
  assign n6511 = n6508 | n6510;
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:38 */
  assign n6512 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1922:33 */
  assign n6514 = n6512 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1931:46 */
  assign n6516 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1931:50 */
  assign n6517 = ~n6516;
  /*# upstream/rtl/T80/T80_MCode.vhd:1931:41 */
  assign n6520 = n6517 ? 4'b0110 : 4'b1110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1925:33 */
  assign n6522 = n6512 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1937:33 */
  assign n6524 = n6512 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1942:33 */
  assign n6526 = n6512 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n6527 = {n6526, n6524, n6522, n6514};
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6530 = 3'b101;
      4'b0100: n6530 = 3'b101;
      4'b0010: n6530 = n2482;
      4'b0001: n6530 = n2482;
      default: n6530 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6533 = 4'b0000;
      4'b0100: n6533 = 4'b0000;
      4'b0010: n6533 = n6520;
      4'b0001: n6533 = 4'b1100;
      default: n6533 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6535 = 3'b000;
      4'b0100: n6535 = 3'b000;
      4'b0010: n6535 = 3'b111;
      4'b0001: n6535 = 3'b000;
      default: n6535 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6538 = 4'b0000;
      4'b0100: n6538 = 4'b0000;
      4'b0010: n6538 = 4'b0110;
      4'b0001: n6538 = 4'b0000;
      default: n6538 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6540 = n2485;
      4'b0100: n6540 = n2485;
      4'b0010: n6540 = 4'b0111;
      4'b0001: n6540 = n2485;
      default: n6540 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6543 = 1'b0;
      4'b0100: n6543 = 1'b0;
      4'b0010: n6543 = 1'b1;
      4'b0001: n6543 = 1'b0;
      default: n6543 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6546 = 1'b0;
      4'b0100: n6546 = 1'b0;
      4'b0010: n6546 = 1'b1;
      4'b0001: n6546 = 1'b0;
      default: n6546 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6549 = 3'b111;
      4'b0100: n6549 = 3'b111;
      4'b0010: n6549 = 3'b111;
      4'b0001: n6549 = 3'b010;
      default: n6549 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6552 = 1'b0;
      4'b0100: n6552 = 1'b1;
      4'b0010: n6552 = 1'b0;
      4'b0001: n6552 = 1'b0;
      default: n6552 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6556 = 1'b1;
      4'b0100: n6556 = 1'b1;
      4'b0010: n6556 = 1'b0;
      4'b0001: n6556 = 1'b0;
      default: n6556 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  always @*
    case (n6527)
      4'b1000: n6560 = 1'b0;
      4'b0100: n6560 = 1'b1;
      4'b0010: n6560 = 1'b1;
      4'b0001: n6560 = 1'b0;
      default: n6560 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:25 */
  assign n6562 = ir == 8'b10100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:41 */
  assign n6564 = ir == 8'b10101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:41 */
  assign n6565 = n6562 | n6564;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:54 */
  assign n6567 = ir == 8'b10110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:54 */
  assign n6568 = n6565 | n6567;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:67 */
  assign n6570 = ir == 8'b10111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1918:67 */
  assign n6571 = n6568 | n6570;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:25 */
  assign n6573 = ir == 8'b01000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:40 */
  assign n6575 = ir == 8'b01001100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:40 */
  assign n6576 = n6573 | n6575;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:51 */
  assign n6578 = ir == 8'b01010100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:51 */
  assign n6579 = n6576 | n6578;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:62 */
  assign n6581 = ir == 8'b01011100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:62 */
  assign n6582 = n6579 | n6581;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:73 */
  assign n6584 = ir == 8'b01100100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:73 */
  assign n6585 = n6582 | n6584;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:84 */
  assign n6587 = ir == 8'b01101100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:84 */
  assign n6588 = n6585 | n6587;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:95 */
  assign n6590 = ir == 8'b01110100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:95 */
  assign n6591 = n6588 | n6590;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:106 */
  assign n6593 = ir == 8'b01111100;
  /*# upstream/rtl/T80/T80_MCode.vhd:1947:106 */
  assign n6594 = n6591 | n6593;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:25 */
  assign n6596 = ir == 8'b01000110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:40 */
  assign n6598 = ir == 8'b01001110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:40 */
  assign n6599 = n6596 | n6598;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:51 */
  assign n6601 = ir == 8'b01100110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:51 */
  assign n6602 = n6599 | n6601;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:62 */
  assign n6604 = ir == 8'b01101110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1954:62 */
  assign n6605 = n6602 | n6604;
  /*# upstream/rtl/T80/T80_MCode.vhd:1957:25 */
  assign n6607 = ir == 8'b01010110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1957:40 */
  assign n6609 = ir == 8'b01110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1957:40 */
  assign n6610 = n6607 | n6609;
  /*# upstream/rtl/T80/T80_MCode.vhd:1960:25 */
  assign n6612 = ir == 8'b01011110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1960:40 */
  assign n6614 = ir == 8'b01111110;
  /*# upstream/rtl/T80/T80_MCode.vhd:1960:40 */
  assign n6615 = n6612 | n6614;
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:38 */
  assign n6616 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1968:33 */
  assign n6618 = n6616 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1976:68 */
  assign n6620 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1976:46 */
  assign n6621 = {29'b0, n6620};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1978:78 */
  assign n6622 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1977:41 */
  assign n6625 = n6621 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1977:47 */
  assign n6627 = n6621 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1977:47 */
  assign n6628 = n6625 | n6627;
  /*# upstream/rtl/T80/T80_MCode.vhd:1977:49 */
  assign n6630 = n6621 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1977:49 */
  assign n6631 = n6628 | n6630;
  /*# upstream/rtl/T80/T80_MCode.vhd:1976:41 */
  always @*
    case (n6631)
      1'b1: n6633 = 1'b1;
      default: n6633 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1976:41 */
  always @*
    case (n6631)
      1'b1: n6635 = n6622;
      default: n6635 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1976:41 */
  always @*
    case (n6631)
      1'b1: n6638 = 1'b0;
      default: n6638 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1970:33 */
  assign n6640 = n6616 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1992:68 */
  assign n6642 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1992:46 */
  assign n6643 = {29'b0, n6642};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:1994:78 */
  assign n6644 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1993:41 */
  assign n6647 = n6643 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:1993:47 */
  assign n6649 = n6643 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:1993:47 */
  assign n6650 = n6647 | n6649;
  /*# upstream/rtl/T80/T80_MCode.vhd:1993:49 */
  assign n6652 = n6643 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1993:49 */
  assign n6653 = n6650 | n6652;
  /*# upstream/rtl/T80/T80_MCode.vhd:1992:41 */
  always @*
    case (n6653)
      1'b1: n6655 = 1'b0;
      default: n6655 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1992:41 */
  always @*
    case (n6653)
      1'b1: n6657 = n6644;
      default: n6657 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1992:41 */
  always @*
    case (n6653)
      1'b1: n6660 = 1'b0;
      default: n6660 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1986:33 */
  assign n6662 = n6616 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  assign n6663 = {n6662, n6640, n6618};
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6665 = n2482;
      3'b010: n6665 = 3'b100;
      3'b001: n6665 = n2482;
      default: n6665 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6669 = 1'b1;
      3'b010: n6669 = 1'b1;
      3'b001: n6669 = 1'b0;
      default: n6669 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6671 = 3'b100;
      3'b010: n6671 = 3'b101;
      3'b001: n6671 = 3'b000;
      default: n6671 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6673 = n6655;
      3'b010: n6673 = n6633;
      3'b001: n6673 = 1'b0;
      default: n6673 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6675 = n6657;
      3'b010: n6675 = n6635;
      3'b001: n6675 = 2'b00;
      default: n6675 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6677 = n6660;
      3'b010: n6677 = n6638;
      3'b001: n6677 = 1'b0;
      default: n6677 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6680 = 4'b0001;
      3'b010: n6680 = 4'b0001;
      3'b001: n6680 = n2485;
      default: n6680 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6684 = 1'b1;
      3'b010: n6684 = 1'b1;
      3'b001: n6684 = 1'b0;
      default: n6684 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6687 = 2'b00;
      3'b010: n6687 = 2'b11;
      3'b001: n6687 = 2'b00;
      default: n6687 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6691 = 1'b1;
      3'b010: n6691 = 1'b1;
      3'b001: n6691 = 1'b0;
      default: n6691 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1967:33 */
  always @*
    case (n6663)
      3'b100: n6695 = 1'b0;
      3'b010: n6695 = 1'b1;
      3'b001: n6695 = 1'b1;
      default: n6695 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:25 */
  assign n6697 = ir == 8'b01001010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:40 */
  assign n6699 = ir == 8'b01011010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:40 */
  assign n6700 = n6697 | n6699;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:51 */
  assign n6702 = ir == 8'b01101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:51 */
  assign n6703 = n6700 | n6702;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:62 */
  assign n6705 = ir == 8'b01111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:1964:62 */
  assign n6706 = n6703 | n6705;
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:38 */
  assign n6707 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2005:33 */
  assign n6709 = n6707 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2013:68 */
  assign n6711 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2013:46 */
  assign n6712 = {29'b0, n6711};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2015:78 */
  assign n6713 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2014:41 */
  assign n6716 = n6712 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2014:47 */
  assign n6718 = n6712 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2014:47 */
  assign n6719 = n6716 | n6718;
  /*# upstream/rtl/T80/T80_MCode.vhd:2014:49 */
  assign n6721 = n6712 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2014:49 */
  assign n6722 = n6719 | n6721;
  /*# upstream/rtl/T80/T80_MCode.vhd:2013:41 */
  always @*
    case (n6722)
      1'b1: n6724 = 1'b1;
      default: n6724 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2013:41 */
  always @*
    case (n6722)
      1'b1: n6726 = n6713;
      default: n6726 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2013:41 */
  always @*
    case (n6722)
      1'b1: n6729 = 1'b0;
      default: n6729 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2007:33 */
  assign n6731 = n6707 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2029:68 */
  assign n6733 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2029:46 */
  assign n6734 = {29'b0, n6733};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2031:78 */
  assign n6735 = ir[5:4]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2030:41 */
  assign n6737 = n6734 == 31'b0000000000000000000000000000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2030:47 */
  assign n6739 = n6734 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2030:47 */
  assign n6740 = n6737 | n6739;
  /*# upstream/rtl/T80/T80_MCode.vhd:2030:49 */
  assign n6742 = n6734 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2030:49 */
  assign n6743 = n6740 | n6742;
  /*# upstream/rtl/T80/T80_MCode.vhd:2029:41 */
  always @*
    case (n6743)
      1'b1: n6746 = 1'b0;
      default: n6746 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2029:41 */
  always @*
    case (n6743)
      1'b1: n6748 = n6735;
      default: n6748 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2029:41 */
  always @*
    case (n6743)
      1'b1: n6751 = 1'b0;
      default: n6751 = 1'b1;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2023:33 */
  assign n6753 = n6707 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  assign n6754 = {n6753, n6731, n6709};
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6756 = n2482;
      3'b010: n6756 = 3'b100;
      3'b001: n6756 = n2482;
      default: n6756 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6760 = 1'b1;
      3'b010: n6760 = 1'b1;
      3'b001: n6760 = 1'b0;
      default: n6760 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6762 = 3'b100;
      3'b010: n6762 = 3'b101;
      3'b001: n6762 = 3'b000;
      default: n6762 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6764 = n6746;
      3'b010: n6764 = n6724;
      3'b001: n6764 = 1'b0;
      default: n6764 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6766 = n6748;
      3'b010: n6766 = n6726;
      3'b001: n6766 = 2'b00;
      default: n6766 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6768 = n6751;
      3'b010: n6768 = n6729;
      3'b001: n6768 = 1'b0;
      default: n6768 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6771 = 4'b0011;
      3'b010: n6771 = 4'b0011;
      3'b001: n6771 = n2485;
      default: n6771 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6775 = 1'b1;
      3'b010: n6775 = 1'b1;
      3'b001: n6775 = 1'b0;
      default: n6775 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6778 = 2'b00;
      3'b010: n6778 = 2'b11;
      3'b001: n6778 = 2'b00;
      default: n6778 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6782 = 1'b1;
      3'b010: n6782 = 1'b1;
      3'b001: n6782 = 1'b0;
      default: n6782 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2004:33 */
  always @*
    case (n6754)
      3'b100: n6786 = 1'b0;
      3'b010: n6786 = 1'b1;
      3'b001: n6786 = 1'b1;
      default: n6786 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:25 */
  assign n6788 = ir == 8'b01000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:40 */
  assign n6790 = ir == 8'b01010010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:40 */
  assign n6791 = n6788 | n6790;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:51 */
  assign n6793 = ir == 8'b01100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:51 */
  assign n6794 = n6791 | n6793;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:62 */
  assign n6796 = ir == 8'b01110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2001:62 */
  assign n6797 = n6794 | n6796;
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:38 */
  assign n6798 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2041:33 */
  assign n6800 = n6798 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2043:33 */
  assign n6804 = n6798 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2050:33 */
  assign n6806 = n6798 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2055:33 */
  assign n6808 = n6798 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  assign n6809 = {n6808, n6806, n6804, n6800};
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6811 = n2482;
      4'b0100: n6811 = 3'b100;
      4'b0010: n6811 = n2482;
      4'b0001: n6811 = n2482;
      default: n6811 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6814 = 1'b0;
      4'b0100: n6814 = 1'b0;
      4'b0010: n6814 = 1'b1;
      4'b0001: n6814 = 1'b0;
      default: n6814 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6816 = 3'b000;
      4'b0100: n6816 = 3'b000;
      4'b0010: n6816 = 3'b111;
      4'b0001: n6816 = 3'b000;
      default: n6816 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6818 = 3'b000;
      4'b0100: n6818 = 3'b000;
      4'b0010: n6818 = 3'b110;
      4'b0001: n6818 = 3'b000;
      default: n6818 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6820 = n2485;
      4'b0100: n6820 = n2485;
      4'b0010: n6820 = 4'b1101;
      4'b0001: n6820 = n2485;
      default: n6820 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6823 = 1'b0;
      4'b0100: n6823 = 1'b0;
      4'b0010: n6823 = 1'b1;
      4'b0001: n6823 = 1'b0;
      default: n6823 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6827 = 3'b111;
      4'b0100: n6827 = 3'b010;
      4'b0010: n6827 = 3'b111;
      4'b0001: n6827 = 3'b010;
      default: n6827 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6830 = 1'b0;
      4'b0100: n6830 = 1'b1;
      4'b0010: n6830 = 1'b0;
      4'b0001: n6830 = 1'b0;
      default: n6830 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6833 = 1'b0;
      4'b0100: n6833 = 1'b1;
      4'b0010: n6833 = 1'b0;
      4'b0001: n6833 = 1'b0;
      default: n6833 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6836 = 1'b1;
      4'b0100: n6836 = 1'b0;
      4'b0010: n6836 = 1'b0;
      4'b0001: n6836 = 1'b0;
      default: n6836 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  always @*
    case (n6809)
      4'b1000: n6839 = 1'b0;
      4'b0100: n6839 = 1'b0;
      4'b0010: n6839 = 1'b1;
      4'b0001: n6839 = 1'b0;
      default: n6839 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2037:25 */
  assign n6841 = ir == 8'b01101111;
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:38 */
  assign n6842 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2063:33 */
  assign n6844 = n6842 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2065:33 */
  assign n6848 = n6842 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2072:33 */
  assign n6850 = n6842 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2077:33 */
  assign n6852 = n6842 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  assign n6853 = {n6852, n6850, n6848, n6844};
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6855 = n2482;
      4'b0100: n6855 = 3'b100;
      4'b0010: n6855 = n2482;
      4'b0001: n6855 = n2482;
      default: n6855 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6858 = 1'b0;
      4'b0100: n6858 = 1'b0;
      4'b0010: n6858 = 1'b1;
      4'b0001: n6858 = 1'b0;
      default: n6858 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6860 = 3'b000;
      4'b0100: n6860 = 3'b000;
      4'b0010: n6860 = 3'b111;
      4'b0001: n6860 = 3'b000;
      default: n6860 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6862 = 3'b000;
      4'b0100: n6862 = 3'b000;
      4'b0010: n6862 = 3'b110;
      4'b0001: n6862 = 3'b000;
      default: n6862 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6864 = n2485;
      4'b0100: n6864 = n2485;
      4'b0010: n6864 = 4'b1110;
      4'b0001: n6864 = n2485;
      default: n6864 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6867 = 1'b0;
      4'b0100: n6867 = 1'b0;
      4'b0010: n6867 = 1'b1;
      4'b0001: n6867 = 1'b0;
      default: n6867 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6871 = 3'b111;
      4'b0100: n6871 = 3'b010;
      4'b0010: n6871 = 3'b111;
      4'b0001: n6871 = 3'b010;
      default: n6871 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6874 = 1'b0;
      4'b0100: n6874 = 1'b1;
      4'b0010: n6874 = 1'b0;
      4'b0001: n6874 = 1'b0;
      default: n6874 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6877 = 1'b0;
      4'b0100: n6877 = 1'b1;
      4'b0010: n6877 = 1'b0;
      4'b0001: n6877 = 1'b0;
      default: n6877 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6880 = 1'b1;
      4'b0100: n6880 = 1'b0;
      4'b0010: n6880 = 1'b0;
      4'b0001: n6880 = 1'b0;
      default: n6880 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  always @*
    case (n6853)
      4'b1000: n6883 = 1'b0;
      4'b0100: n6883 = 1'b0;
      4'b0010: n6883 = 1'b1;
      4'b0001: n6883 = 1'b0;
      default: n6883 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2059:25 */
  assign n6885 = ir == 8'b01100111;
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:38 */
  assign n6886 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2085:33 */
  assign n6888 = n6886 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2087:33 */
  assign n6890 = n6886 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2091:33 */
  assign n6892 = n6886 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  assign n6893 = {n6892, n6890, n6888};
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6897 = 4'b0111;
      3'b010: n6897 = 4'b0111;
      3'b001: n6897 = 4'b0000;
      default: n6897 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6901 = 3'b111;
      3'b010: n6901 = 3'b101;
      3'b001: n6901 = 3'b101;
      default: n6901 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6904 = 1'b1;
      3'b010: n6904 = 1'b0;
      3'b001: n6904 = 1'b0;
      default: n6904 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6907 = 1'b0;
      3'b010: n6907 = 1'b1;
      3'b001: n6907 = 1'b0;
      default: n6907 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6910 = 1'b1;
      3'b010: n6910 = 1'b0;
      3'b001: n6910 = 1'b0;
      default: n6910 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  always @*
    case (n6893)
      3'b100: n6913 = 1'b1;
      3'b010: n6913 = 1'b0;
      3'b001: n6913 = 1'b0;
      default: n6913 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:25 */
  assign n6915 = ir == 8'b01000101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:40 */
  assign n6917 = ir == 8'b01001101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:40 */
  assign n6918 = n6915 | n6917;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:51 */
  assign n6920 = ir == 8'b01010101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:51 */
  assign n6921 = n6918 | n6920;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:62 */
  assign n6923 = ir == 8'b01011101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:62 */
  assign n6924 = n6921 | n6923;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:73 */
  assign n6926 = ir == 8'b01100101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:73 */
  assign n6927 = n6924 | n6926;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:84 */
  assign n6929 = ir == 8'b01101101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:84 */
  assign n6930 = n6927 | n6929;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:95 */
  assign n6932 = ir == 8'b01110101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:95 */
  assign n6933 = n6930 | n6932;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:106 */
  assign n6935 = ir == 8'b01111101;
  /*# upstream/rtl/T80/T80_MCode.vhd:2081:106 */
  assign n6936 = n6933 | n6935;
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:38 */
  assign n6937 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2102:33 */
  assign n6939 = n6937 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2107:46 */
  assign n6940 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2107:59 */
  assign n6942 = n6940 != 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2109:78 */
  assign n6943 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2107:41 */
  assign n6946 = n6942 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2107:41 */
  assign n6948 = n6942 ? n6943 : 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2105:33 */
  assign n6950 = n6937 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  assign n6951 = {n6950, n6939};
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6953 = n6946;
      2'b01: n6953 = 1'b0;
      default: n6953 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6955 = n6948;
      2'b01: n6955 = 3'b000;
      default: n6955 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6958 = 3'b111;
      2'b01: n6958 = 3'b000;
      default: n6958 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6961 = 1'b1;
      2'b01: n6961 = 1'b0;
      default: n6961 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6964 = 1'b1;
      2'b01: n6964 = 1'b0;
      default: n6964 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2101:33 */
  always @*
    case (n6951)
      2'b10: n6967 = 2'b00;
      2'b01: n6967 = 2'b01;
      default: n6967 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:25 */
  assign n6969 = ir == 8'b01000000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:40 */
  assign n6971 = ir == 8'b01001000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:40 */
  assign n6972 = n6969 | n6971;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:51 */
  assign n6974 = ir == 8'b01010000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:51 */
  assign n6975 = n6972 | n6974;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:62 */
  assign n6977 = ir == 8'b01011000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:62 */
  assign n6978 = n6975 | n6977;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:73 */
  assign n6980 = ir == 8'b01100000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:73 */
  assign n6981 = n6978 | n6980;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:84 */
  assign n6983 = ir == 8'b01101000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:84 */
  assign n6984 = n6981 | n6983;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:95 */
  assign n6986 = ir == 8'b01110000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:95 */
  assign n6987 = n6984 | n6986;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:106 */
  assign n6989 = ir == 8'b01111000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2098:106 */
  assign n6990 = n6987 | n6989;
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:38 */
  assign n6991 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2122:78 */
  assign n6992 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2123:46 */
  assign n6993 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2123:59 */
  assign n6995 = n6993 == 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2123:41 */
  assign n6998 = n6995 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2119:33 */
  assign n7000 = n6991 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2126:33 */
  assign n7002 = n6991 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  assign n7003 = {n7002, n7000};
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7005 = 3'b000;
      2'b01: n7005 = n6992;
      default: n7005 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7007 = 1'b0;
      2'b01: n7007 = n6998;
      default: n7007 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7010 = 3'b111;
      2'b01: n7010 = 3'b000;
      default: n7010 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7013 = 1'b1;
      2'b01: n7013 = 1'b0;
      default: n7013 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7016 = 2'b00;
      2'b01: n7016 = 2'b01;
      default: n7016 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  always @*
    case (n7003)
      2'b10: n7019 = 1'b1;
      2'b01: n7019 = 1'b0;
      default: n7019 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:25 */
  assign n7021 = ir == 8'b01000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:40 */
  assign n7023 = ir == 8'b01001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:40 */
  assign n7024 = n7021 | n7023;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:51 */
  assign n7026 = ir == 8'b01010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:51 */
  assign n7027 = n7024 | n7026;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:62 */
  assign n7029 = ir == 8'b01011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:62 */
  assign n7030 = n7027 | n7029;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:73 */
  assign n7032 = ir == 8'b01100001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:73 */
  assign n7033 = n7030 | n7032;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:84 */
  assign n7035 = ir == 8'b01101001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:84 */
  assign n7036 = n7033 | n7035;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:95 */
  assign n7038 = ir == 8'b01110001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:95 */
  assign n7039 = n7036 | n7038;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:106 */
  assign n7041 = ir == 8'b01111001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2114:106 */
  assign n7042 = n7039 | n7041;
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:38 */
  assign n7043 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2144:59 */
  assign n7044 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2135:33 */
  assign n7046 = n7043 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2145:33 */
  assign n7048 = n7043 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2150:46 */
  assign n7049 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2150:50 */
  assign n7050 = ~n7049;
  /*# upstream/rtl/T80/T80_MCode.vhd:2150:41 */
  assign n7053 = n7050 ? 4'b0110 : 4'b1110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2149:33 */
  assign n7055 = n7043 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2157:33 */
  assign n7057 = n7043 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7058 = {n7057, n7055, n7048, n7046};
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7061 = 3'b101;
      4'b0100: n7061 = n2482;
      4'b0010: n7061 = n2482;
      4'b0001: n7061 = 3'b101;
      default: n7061 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2150:41 */
  assign n7062 = n7053[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7064 = 3'b000;
      4'b0100: n7064 = n7062;
      4'b0010: n7064 = 3'b000;
      4'b0001: n7064 = 3'b000;
      default: n7064 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2150:41 */
  assign n7065 = n7053[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7067 = 1'b0;
      4'b0100: n7067 = n7065;
      4'b0010: n7067 = 1'b0;
      4'b0001: n7067 = n7044;
      default: n7067 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7070 = 1'b0;
      4'b0100: n7070 = 1'b0;
      4'b0010: n7070 = 1'b0;
      4'b0001: n7070 = 1'b1;
      default: n7070 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7073 = 4'b0000;
      4'b0100: n7073 = 4'b0000;
      4'b0010: n7073 = 4'b0000;
      4'b0001: n7073 = 4'b0000;
      default: n7073 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7077 = 4'b0000;
      4'b0100: n7077 = 4'b0000;
      4'b0010: n7077 = 4'b0110;
      4'b0001: n7077 = 4'b1010;
      default: n7077 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7079 = n2485;
      4'b0100: n7079 = n2485;
      4'b0010: n7079 = n2485;
      4'b0001: n7079 = 4'b0010;
      default: n7079 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7082 = 1'b0;
      4'b0100: n7082 = 1'b0;
      4'b0010: n7082 = 1'b0;
      4'b0001: n7082 = 1'b1;
      default: n7082 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7086 = 3'b111;
      4'b0100: n7086 = 3'b111;
      4'b0010: n7086 = 3'b010;
      4'b0001: n7086 = 3'b000;
      default: n7086 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7089 = 1'b0;
      4'b0100: n7089 = 1'b0;
      4'b0010: n7089 = 1'b1;
      4'b0001: n7089 = 1'b0;
      default: n7089 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7092 = 1'b0;
      4'b0100: n7092 = 1'b1;
      4'b0010: n7092 = 1'b0;
      4'b0001: n7092 = 1'b0;
      default: n7092 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7095 = 2'b00;
      4'b0100: n7095 = 2'b00;
      4'b0010: n7095 = 2'b00;
      4'b0001: n7095 = 2'b11;
      default: n7095 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7098 = 1'b1;
      4'b0100: n7098 = 1'b0;
      4'b0010: n7098 = 1'b0;
      4'b0001: n7098 = 1'b0;
      default: n7098 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  always @*
    case (n7058)
      4'b1000: n7101 = 1'b0;
      4'b0100: n7101 = 1'b1;
      4'b0010: n7101 = 1'b0;
      4'b0001: n7101 = 1'b0;
      default: n7101 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:25 */
  assign n7103 = ir == 8'b10100010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:41 */
  assign n7105 = ir == 8'b10101010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:41 */
  assign n7106 = n7103 | n7105;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:54 */
  assign n7108 = ir == 8'b10110010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:54 */
  assign n7109 = n7106 | n7108;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:67 */
  assign n7111 = ir == 8'b10111010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2131:67 */
  assign n7112 = n7109 | n7111;
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:38 */
  assign n7113 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2166:33 */
  assign n7115 = n7113 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2178:59 */
  assign n7116 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2174:33 */
  assign n7118 = n7113 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2180:46 */
  assign n7119 = ir[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2180:50 */
  assign n7120 = ~n7119;
  /*# upstream/rtl/T80/T80_MCode.vhd:2180:41 */
  assign n7123 = n7120 ? 4'b0110 : 4'b1110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2179:33 */
  assign n7125 = n7113 == 31'b0000000000000000000000000000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2188:33 */
  assign n7127 = n7113 == 31'b0000000000000000000000000000100;
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7128 = {n7127, n7125, n7118, n7115};
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7131 = 3'b101;
      4'b0100: n7131 = n2482;
      4'b0010: n7131 = n2482;
      4'b0001: n7131 = 3'b101;
      default: n7131 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2180:41 */
  assign n7132 = n7123[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7134 = 3'b000;
      4'b0100: n7134 = n7132;
      4'b0010: n7134 = 3'b000;
      4'b0001: n7134 = 3'b000;
      default: n7134 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2180:41 */
  assign n7135 = n7123[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7137 = 1'b0;
      4'b0100: n7137 = n7135;
      4'b0010: n7137 = n7116;
      4'b0001: n7137 = 1'b0;
      default: n7137 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7140 = 1'b0;
      4'b0100: n7140 = 1'b0;
      4'b0010: n7140 = 1'b0;
      4'b0001: n7140 = 1'b1;
      default: n7140 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7143 = 4'b0000;
      4'b0100: n7143 = 4'b0000;
      4'b0010: n7143 = 4'b0000;
      4'b0001: n7143 = 4'b0000;
      default: n7143 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7147 = 4'b0000;
      4'b0100: n7147 = 4'b0000;
      4'b0010: n7147 = 4'b0110;
      4'b0001: n7147 = 4'b1010;
      default: n7147 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7149 = n2485;
      4'b0100: n7149 = n2485;
      4'b0010: n7149 = n2485;
      4'b0001: n7149 = 4'b0010;
      default: n7149 = n2485;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7152 = 1'b0;
      4'b0100: n7152 = 1'b0;
      4'b0010: n7152 = 1'b0;
      4'b0001: n7152 = 1'b1;
      default: n7152 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7156 = 3'b111;
      4'b0100: n7156 = 3'b111;
      4'b0010: n7156 = 3'b000;
      4'b0001: n7156 = 3'b010;
      default: n7156 = 3'b111;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7159 = 1'b0;
      4'b0100: n7159 = 1'b1;
      4'b0010: n7159 = 1'b0;
      4'b0001: n7159 = 1'b0;
      default: n7159 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7162 = 1'b0;
      4'b0100: n7162 = 1'b1;
      4'b0010: n7162 = 1'b0;
      4'b0001: n7162 = 1'b0;
      default: n7162 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7165 = 2'b00;
      4'b0100: n7165 = 2'b00;
      4'b0010: n7165 = 2'b11;
      4'b0001: n7165 = 2'b00;
      default: n7165 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7168 = 1'b1;
      4'b0100: n7168 = 1'b0;
      4'b0010: n7168 = 1'b0;
      4'b0001: n7168 = 1'b0;
      default: n7168 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  always @*
    case (n7128)
      4'b1000: n7171 = 1'b0;
      4'b0100: n7171 = 1'b1;
      4'b0010: n7171 = 1'b0;
      4'b0001: n7171 = 1'b0;
      default: n7171 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:25 */
  assign n7173 = ir == 8'b10100011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:41 */
  assign n7175 = ir == 8'b10101011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:41 */
  assign n7176 = n7173 | n7175;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:54 */
  assign n7178 = ir == 8'b10110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:54 */
  assign n7179 = n7176 | n7178;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:67 */
  assign n7181 = ir == 8'b10111011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2162:67 */
  assign n7182 = n7179 | n7181;
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:46 */
  assign n7183 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2201:78 */
  assign n7184 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2198:41 */
  assign n7187 = n7183 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2203:41 */
  assign n7190 = n7183 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  assign n7191 = {n7190, n7187};
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7193 = 3'b100;
      2'b01: n7193 = 3'b000;
      default: n7193 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7195 = 3'b000;
      2'b01: n7195 = n7184;
      default: n7195 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7197 = 1'b0;
      2'b01: n7197 = 1'b0;
      default: n7197 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7200 = 1'b0;
      2'b01: n7200 = 1'b1;
      default: n7200 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7203 = 1'b1;
      2'b01: n7203 = 1'b0;
      default: n7203 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2197:41 */
  always @*
    case (n7191)
      2'b10: n7207 = 1'b1;
      2'b01: n7207 = 1'b1;
      default: n7207 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7210 = r800_mode ? 3'b010 : 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7212 = r800_mode ? n7193 : 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7213 = {n7197, n7195};
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7215 = r800_mode ? n7213 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7217 = r800_mode ? n7200 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7219 = r800_mode ? n7203 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7221 = r800_mode ? n7207 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:25 */
  assign n7223 = ir == 8'b11000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:40 */
  assign n7225 = ir == 8'b11001001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:40 */
  assign n7226 = n7223 | n7225;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:51 */
  assign n7228 = ir == 8'b11010001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:51 */
  assign n7229 = n7226 | n7228;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:62 */
  assign n7231 = ir == 8'b11011001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2193:62 */
  assign n7232 = n7229 | n7231;
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:46 */
  assign n7233 = {28'b0, mcycle};  // uext
  /*# upstream/rtl/T80/T80_MCode.vhd:2217:58 */
  assign n7235 = n2477 == 2'b11;
  /*# upstream/rtl/T80/T80_MCode.vhd:2217:49 */
  assign n7238 = {1'b0, n2477, 1'b0};
  /*# upstream/rtl/T80/T80_MCode.vhd:2217:49 */
  assign n7240 = n7235 ? 4'b1000 : n7238;
  /*# upstream/rtl/T80/T80_MCode.vhd:2215:41 */
  assign n7243 = n7233 == 31'b0000000000000000000000000000001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2225:41 */
  assign n7246 = n7233 == 31'b0000000000000000000000000000010;
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  assign n7247 = {n7246, n7243};
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  always @*
    case (n7247)
      2'b10: n7249 = 3'b101;
      2'b01: n7249 = n2482;
      default: n7249 = n2482;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  always @*
    case (n7247)
      2'b10: n7251 = 3'b100;
      2'b01: n7251 = 3'b100;
      default: n7251 = 3'b000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  always @*
    case (n7247)
      2'b10: n7253 = 4'b0000;
      2'b01: n7253 = n7240;
      default: n7253 = 4'b0000;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  always @*
    case (n7247)
      2'b10: n7256 = 1'b1;
      2'b01: n7256 = 1'b0;
      default: n7256 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2214:41 */
  always @*
    case (n7247)
      2'b10: n7260 = 1'b1;
      2'b01: n7260 = 1'b1;
      default: n7260 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7263 = r800_mode ? 3'b010 : 3'b001;
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7264 = r800_mode ? n7249 : n2482;
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7266 = r800_mode ? n7251 : 3'b000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7268 = r800_mode ? n7253 : 4'b0000;
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7270 = r800_mode ? n7256 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7272 = r800_mode ? n7260 : 1'b0;
  /*# upstream/rtl/T80/T80_MCode.vhd:2210:25 */
  assign n7274 = ir == 8'b11000011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2210:40 */
  assign n7276 = ir == 8'b11110011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2210:40 */
  assign n7277 = n7274 | n7276;
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  assign n7278 = {n7277, n7232, n7182, n7112, n7042, n6990, n6936, n6885, n6841, n6797, n6706, n6615, n6610, n6605, n6594, n6571, n6511, n6450, n6388, n6320, n6318, n6316, n6314, n6312, n6307};
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7294 = n7263;
      25'b0100000000000000000000000: n7294 = n7210;
      25'b0010000000000000000000000: n7294 = 3'b100;
      25'b0001000000000000000000000: n7294 = 3'b100;
      25'b0000100000000000000000000: n7294 = 3'b010;
      25'b0000010000000000000000000: n7294 = 3'b010;
      25'b0000001000000000000000000: n7294 = 3'b011;
      25'b0000000100000000000000000: n7294 = 3'b100;
      25'b0000000010000000000000000: n7294 = 3'b100;
      25'b0000000001000000000000000: n7294 = 3'b011;
      25'b0000000000100000000000000: n7294 = 3'b011;
      25'b0000000000010000000000000: n7294 = 3'b001;
      25'b0000000000001000000000000: n7294 = 3'b001;
      25'b0000000000000100000000000: n7294 = 3'b001;
      25'b0000000000000010000000000: n7294 = 3'b001;
      25'b0000000000000001000000000: n7294 = 3'b100;
      25'b0000000000000000100000000: n7294 = 3'b100;
      25'b0000000000000000010000000: n7294 = 3'b101;
      25'b0000000000000000001000000: n7294 = 3'b101;
      25'b0000000000000000000100000: n7294 = 3'b001;
      25'b0000000000000000000010000: n7294 = 3'b001;
      25'b0000000000000000000001000: n7294 = 3'b001;
      25'b0000000000000000000000100: n7294 = 3'b001;
      25'b0000000000000000000000010: n7294 = 3'b001;
      25'b0000000000000000000000001: n7294 = 3'b001;
      default: n7294 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7300 = n7264;
      25'b0100000000000000000000000: n7300 = n2482;
      25'b0010000000000000000000000: n7300 = n7131;
      25'b0001000000000000000000000: n7300 = n7061;
      25'b0000100000000000000000000: n7300 = n2482;
      25'b0000010000000000000000000: n7300 = n2482;
      25'b0000001000000000000000000: n7300 = n2482;
      25'b0000000100000000000000000: n7300 = n6855;
      25'b0000000010000000000000000: n7300 = n6811;
      25'b0000000001000000000000000: n7300 = n6756;
      25'b0000000000100000000000000: n7300 = n6665;
      25'b0000000000010000000000000: n7300 = n2482;
      25'b0000000000001000000000000: n7300 = n2482;
      25'b0000000000000100000000000: n7300 = n2482;
      25'b0000000000000010000000000: n7300 = n2482;
      25'b0000000000000001000000000: n7300 = n6530;
      25'b0000000000000000100000000: n7300 = n6474;
      25'b0000000000000000010000000: n7300 = n2482;
      25'b0000000000000000001000000: n7300 = n2482;
      25'b0000000000000000000100000: n7300 = 3'b101;
      25'b0000000000000000000010000: n7300 = 3'b101;
      25'b0000000000000000000001000: n7300 = 3'b101;
      25'b0000000000000000000000100: n7300 = 3'b101;
      25'b0000000000000000000000010: n7300 = n2482;
      25'b0000000000000000000000001: n7300 = n2482;
      default: n7300 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7303 = 1'b0;
      25'b0100000000000000000000000: n7303 = 1'b0;
      25'b0010000000000000000000000: n7303 = 1'b0;
      25'b0001000000000000000000000: n7303 = 1'b0;
      25'b0000100000000000000000000: n7303 = 1'b0;
      25'b0000010000000000000000000: n7303 = 1'b0;
      25'b0000001000000000000000000: n7303 = 1'b0;
      25'b0000000100000000000000000: n7303 = 1'b0;
      25'b0000000010000000000000000: n7303 = 1'b0;
      25'b0000000001000000000000000: n7303 = 1'b0;
      25'b0000000000100000000000000: n7303 = 1'b0;
      25'b0000000000010000000000000: n7303 = 1'b0;
      25'b0000000000001000000000000: n7303 = 1'b0;
      25'b0000000000000100000000000: n7303 = 1'b0;
      25'b0000000000000010000000000: n7303 = 1'b0;
      25'b0000000000000001000000000: n7303 = 1'b0;
      25'b0000000000000000100000000: n7303 = 1'b0;
      25'b0000000000000000010000000: n7303 = n6420;
      25'b0000000000000000001000000: n7303 = n6356;
      25'b0000000000000000000100000: n7303 = 1'b0;
      25'b0000000000000000000010000: n7303 = 1'b0;
      25'b0000000000000000000001000: n7303 = 1'b0;
      25'b0000000000000000000000100: n7303 = 1'b0;
      25'b0000000000000000000000010: n7303 = 1'b0;
      25'b0000000000000000000000001: n7303 = 1'b0;
      default: n7303 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7306 = 1'b0;
      25'b0100000000000000000000000: n7306 = 1'b0;
      25'b0010000000000000000000000: n7306 = 1'b0;
      25'b0001000000000000000000000: n7306 = 1'b0;
      25'b0000100000000000000000000: n7306 = 1'b0;
      25'b0000010000000000000000000: n7306 = 1'b0;
      25'b0000001000000000000000000: n7306 = 1'b0;
      25'b0000000100000000000000000: n7306 = 1'b0;
      25'b0000000010000000000000000: n7306 = 1'b0;
      25'b0000000001000000000000000: n7306 = 1'b0;
      25'b0000000000100000000000000: n7306 = 1'b0;
      25'b0000000000010000000000000: n7306 = 1'b0;
      25'b0000000000001000000000000: n7306 = 1'b0;
      25'b0000000000000100000000000: n7306 = 1'b0;
      25'b0000000000000010000000000: n7306 = 1'b0;
      25'b0000000000000001000000000: n7306 = 1'b0;
      25'b0000000000000000100000000: n7306 = 1'b0;
      25'b0000000000000000010000000: n7306 = n6423;
      25'b0000000000000000001000000: n7306 = n6359;
      25'b0000000000000000000100000: n7306 = 1'b0;
      25'b0000000000000000000010000: n7306 = 1'b0;
      25'b0000000000000000000001000: n7306 = 1'b0;
      25'b0000000000000000000000100: n7306 = 1'b0;
      25'b0000000000000000000000010: n7306 = 1'b0;
      25'b0000000000000000000000001: n7306 = 1'b0;
      default: n7306 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n7307 = n6477[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n7308 = n6533[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  assign n7309 = n6897[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7312 = 3'b000;
      25'b0100000000000000000000000: n7312 = 3'b000;
      25'b0010000000000000000000000: n7312 = n7134;
      25'b0001000000000000000000000: n7312 = n7064;
      25'b0000100000000000000000000: n7312 = 3'b000;
      25'b0000010000000000000000000: n7312 = 3'b000;
      25'b0000001000000000000000000: n7312 = n7309;
      25'b0000000100000000000000000: n7312 = 3'b000;
      25'b0000000010000000000000000: n7312 = 3'b000;
      25'b0000000001000000000000000: n7312 = 3'b000;
      25'b0000000000100000000000000: n7312 = 3'b000;
      25'b0000000000010000000000000: n7312 = 3'b000;
      25'b0000000000001000000000000: n7312 = 3'b000;
      25'b0000000000000100000000000: n7312 = 3'b000;
      25'b0000000000000010000000000: n7312 = 3'b000;
      25'b0000000000000001000000000: n7312 = n7308;
      25'b0000000000000000100000000: n7312 = n7307;
      25'b0000000000000000010000000: n7312 = 3'b000;
      25'b0000000000000000001000000: n7312 = 3'b000;
      25'b0000000000000000000100000: n7312 = 3'b000;
      25'b0000000000000000000010000: n7312 = 3'b000;
      25'b0000000000000000000001000: n7312 = 3'b000;
      25'b0000000000000000000000100: n7312 = 3'b000;
      25'b0000000000000000000000010: n7312 = 3'b000;
      25'b0000000000000000000000001: n7312 = 3'b000;
      default: n7312 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n7313 = n6477[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n7314 = n6533[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2084:33 */
  assign n7315 = n6897[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7318 = 1'b0;
      25'b0100000000000000000000000: n7318 = 1'b0;
      25'b0010000000000000000000000: n7318 = n7137;
      25'b0001000000000000000000000: n7318 = n7067;
      25'b0000100000000000000000000: n7318 = 1'b0;
      25'b0000010000000000000000000: n7318 = 1'b0;
      25'b0000001000000000000000000: n7318 = n7315;
      25'b0000000100000000000000000: n7318 = 1'b0;
      25'b0000000010000000000000000: n7318 = 1'b0;
      25'b0000000001000000000000000: n7318 = 1'b0;
      25'b0000000000100000000000000: n7318 = 1'b0;
      25'b0000000000010000000000000: n7318 = 1'b0;
      25'b0000000000001000000000000: n7318 = 1'b0;
      25'b0000000000000100000000000: n7318 = 1'b0;
      25'b0000000000000010000000000: n7318 = 1'b0;
      25'b0000000000000001000000000: n7318 = n7314;
      25'b0000000000000000100000000: n7318 = n7313;
      25'b0000000000000000010000000: n7318 = 1'b0;
      25'b0000000000000000001000000: n7318 = 1'b0;
      25'b0000000000000000000100000: n7318 = 1'b0;
      25'b0000000000000000000010000: n7318 = 1'b0;
      25'b0000000000000000000001000: n7318 = 1'b0;
      25'b0000000000000000000000100: n7318 = 1'b0;
      25'b0000000000000000000000010: n7318 = 1'b0;
      25'b0000000000000000000000001: n7318 = 1'b0;
      default: n7318 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7321 = 1'b0;
      25'b0100000000000000000000000: n7321 = 1'b0;
      25'b0010000000000000000000000: n7321 = n7140;
      25'b0001000000000000000000000: n7321 = n7070;
      25'b0000100000000000000000000: n7321 = 1'b0;
      25'b0000010000000000000000000: n7321 = n6953;
      25'b0000001000000000000000000: n7321 = 1'b0;
      25'b0000000100000000000000000: n7321 = n6858;
      25'b0000000010000000000000000: n7321 = n6814;
      25'b0000000001000000000000000: n7321 = n6760;
      25'b0000000000100000000000000: n7321 = n6669;
      25'b0000000000010000000000000: n7321 = 1'b0;
      25'b0000000000001000000000000: n7321 = 1'b0;
      25'b0000000000000100000000000: n7321 = 1'b0;
      25'b0000000000000010000000000: n7321 = 1'b0;
      25'b0000000000000001000000000: n7321 = 1'b0;
      25'b0000000000000000100000000: n7321 = 1'b0;
      25'b0000000000000000010000000: n7321 = 1'b0;
      25'b0000000000000000001000000: n7321 = n6363;
      25'b0000000000000000000100000: n7321 = 1'b0;
      25'b0000000000000000000010000: n7321 = 1'b0;
      25'b0000000000000000000001000: n7321 = 1'b0;
      25'b0000000000000000000000100: n7321 = 1'b0;
      25'b0000000000000000000000010: n7321 = 1'b0;
      25'b0000000000000000000000001: n7321 = 1'b0;
      default: n7321 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7325 = 1'b0;
      25'b0100000000000000000000000: n7325 = 1'b0;
      25'b0010000000000000000000000: n7325 = 1'b0;
      25'b0001000000000000000000000: n7325 = 1'b0;
      25'b0000100000000000000000000: n7325 = 1'b0;
      25'b0000010000000000000000000: n7325 = 1'b0;
      25'b0000001000000000000000000: n7325 = 1'b0;
      25'b0000000100000000000000000: n7325 = 1'b0;
      25'b0000000010000000000000000: n7325 = 1'b0;
      25'b0000000001000000000000000: n7325 = 1'b0;
      25'b0000000000100000000000000: n7325 = 1'b0;
      25'b0000000000010000000000000: n7325 = 1'b0;
      25'b0000000000001000000000000: n7325 = 1'b0;
      25'b0000000000000100000000000: n7325 = 1'b0;
      25'b0000000000000010000000000: n7325 = 1'b1;
      25'b0000000000000001000000000: n7325 = 1'b0;
      25'b0000000000000000100000000: n7325 = 1'b0;
      25'b0000000000000000010000000: n7325 = 1'b0;
      25'b0000000000000000001000000: n7325 = 1'b0;
      25'b0000000000000000000100000: n7325 = 1'b0;
      25'b0000000000000000000010000: n7325 = 1'b0;
      25'b0000000000000000000001000: n7325 = 1'b0;
      25'b0000000000000000000000100: n7325 = 1'b0;
      25'b0000000000000000000000010: n7325 = 1'b0;
      25'b0000000000000000000000001: n7325 = 1'b0;
      default: n7325 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7327 = n7073[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7328 = n7143[2:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7331 = n7266;
      25'b0100000000000000000000000: n7331 = n7212;
      25'b0010000000000000000000000: n7331 = n7328;
      25'b0001000000000000000000000: n7331 = n7327;
      25'b0000100000000000000000000: n7331 = 3'b000;
      25'b0000010000000000000000000: n7331 = n6955;
      25'b0000001000000000000000000: n7331 = 3'b000;
      25'b0000000100000000000000000: n7331 = n6860;
      25'b0000000010000000000000000: n7331 = n6816;
      25'b0000000001000000000000000: n7331 = n6762;
      25'b0000000000100000000000000: n7331 = n6671;
      25'b0000000000010000000000000: n7331 = 3'b000;
      25'b0000000000001000000000000: n7331 = 3'b000;
      25'b0000000000000100000000000: n7331 = 3'b000;
      25'b0000000000000010000000000: n7331 = 3'b010;
      25'b0000000000000001000000000: n7331 = n6535;
      25'b0000000000000000100000000: n7331 = n6479;
      25'b0000000000000000010000000: n7331 = 3'b000;
      25'b0000000000000000001000000: n7331 = n6365;
      25'b0000000000000000000100000: n7331 = 3'b000;
      25'b0000000000000000000010000: n7331 = 3'b000;
      25'b0000000000000000000001000: n7331 = 3'b000;
      25'b0000000000000000000000100: n7331 = 3'b000;
      25'b0000000000000000000000010: n7331 = 3'b000;
      25'b0000000000000000000000001: n7331 = 3'b000;
      default: n7331 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7333 = n7073[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7334 = n7143[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7337 = 1'b0;
      25'b0100000000000000000000000: n7337 = 1'b0;
      25'b0010000000000000000000000: n7337 = n7334;
      25'b0001000000000000000000000: n7337 = n7333;
      25'b0000100000000000000000000: n7337 = 1'b0;
      25'b0000010000000000000000000: n7337 = 1'b0;
      25'b0000001000000000000000000: n7337 = 1'b0;
      25'b0000000100000000000000000: n7337 = 1'b0;
      25'b0000000010000000000000000: n7337 = 1'b0;
      25'b0000000001000000000000000: n7337 = 1'b0;
      25'b0000000000100000000000000: n7337 = 1'b0;
      25'b0000000000010000000000000: n7337 = 1'b0;
      25'b0000000000001000000000000: n7337 = 1'b0;
      25'b0000000000000100000000000: n7337 = 1'b0;
      25'b0000000000000010000000000: n7337 = 1'b1;
      25'b0000000000000001000000000: n7337 = 1'b0;
      25'b0000000000000000100000000: n7337 = 1'b0;
      25'b0000000000000000010000000: n7337 = 1'b0;
      25'b0000000000000000001000000: n7337 = n6367;
      25'b0000000000000000000100000: n7337 = 1'b0;
      25'b0000000000000000000010000: n7337 = 1'b0;
      25'b0000000000000000000001000: n7337 = 1'b0;
      25'b0000000000000000000000100: n7337 = 1'b0;
      25'b0000000000000000000000010: n7337 = 1'b0;
      25'b0000000000000000000000001: n7337 = 1'b0;
      default: n7337 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  assign n7338 = n6425[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n7339 = n6482[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n7340 = n6538[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  assign n7342 = n6818[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  assign n7343 = n6862[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  assign n7344 = n7005[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7345 = n7077[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7346 = n7147[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7347 = n7215[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7348 = n7268[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7351 = n7348;
      25'b0100000000000000000000000: n7351 = n7347;
      25'b0010000000000000000000000: n7351 = n7346;
      25'b0001000000000000000000000: n7351 = n7345;
      25'b0000100000000000000000000: n7351 = n7344;
      25'b0000010000000000000000000: n7351 = 1'b0;
      25'b0000001000000000000000000: n7351 = 1'b0;
      25'b0000000100000000000000000: n7351 = n7343;
      25'b0000000010000000000000000: n7351 = n7342;
      25'b0000000001000000000000000: n7351 = n6764;
      25'b0000000000100000000000000: n7351 = n6673;
      25'b0000000000010000000000000: n7351 = 1'b0;
      25'b0000000000001000000000000: n7351 = 1'b0;
      25'b0000000000000100000000000: n7351 = 1'b0;
      25'b0000000000000010000000000: n7351 = 1'b1;
      25'b0000000000000001000000000: n7351 = n7340;
      25'b0000000000000000100000000: n7351 = n7339;
      25'b0000000000000000010000000: n7351 = n7338;
      25'b0000000000000000001000000: n7351 = 1'b0;
      25'b0000000000000000000100000: n7351 = 1'b0;
      25'b0000000000000000000010000: n7351 = 1'b0;
      25'b0000000000000000000001000: n7351 = 1'b0;
      25'b0000000000000000000000100: n7351 = 1'b0;
      25'b0000000000000000000000010: n7351 = 1'b0;
      25'b0000000000000000000000001: n7351 = 1'b0;
      default: n7351 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  assign n7352 = n6425[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n7353 = n6482[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n7354 = n6538[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2040:33 */
  assign n7356 = n6818[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2062:33 */
  assign n7357 = n6862[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2118:33 */
  assign n7358 = n7005[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7359 = n7077[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7360 = n7147[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7361 = n7215[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7362 = n7268[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7365 = n7362;
      25'b0100000000000000000000000: n7365 = n7361;
      25'b0010000000000000000000000: n7365 = n7360;
      25'b0001000000000000000000000: n7365 = n7359;
      25'b0000100000000000000000000: n7365 = n7358;
      25'b0000010000000000000000000: n7365 = 2'b00;
      25'b0000001000000000000000000: n7365 = 2'b00;
      25'b0000000100000000000000000: n7365 = n7357;
      25'b0000000010000000000000000: n7365 = n7356;
      25'b0000000001000000000000000: n7365 = n6766;
      25'b0000000000100000000000000: n7365 = n6675;
      25'b0000000000010000000000000: n7365 = 2'b00;
      25'b0000000000001000000000000: n7365 = 2'b00;
      25'b0000000000000100000000000: n7365 = 2'b00;
      25'b0000000000000010000000000: n7365 = 2'b11;
      25'b0000000000000001000000000: n7365 = n7354;
      25'b0000000000000000100000000: n7365 = n7353;
      25'b0000000000000000010000000: n7365 = n7352;
      25'b0000000000000000001000000: n7365 = 2'b00;
      25'b0000000000000000000100000: n7365 = 2'b00;
      25'b0000000000000000000010000: n7365 = 2'b00;
      25'b0000000000000000000001000: n7365 = 2'b00;
      25'b0000000000000000000000100: n7365 = 2'b00;
      25'b0000000000000000000000010: n7365 = 2'b00;
      25'b0000000000000000000000001: n7365 = 2'b00;
      default: n7365 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1856:33 */
  assign n7366 = n6425[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1889:33 */
  assign n7367 = n6482[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1921:33 */
  assign n7368 = n6538[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2134:33 */
  assign n7370 = n7077[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2165:33 */
  assign n7371 = n7147[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2195:33 */
  assign n7372 = n7215[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:2212:33 */
  assign n7373 = n7268[3]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7376 = n7373;
      25'b0100000000000000000000000: n7376 = n7372;
      25'b0010000000000000000000000: n7376 = n7371;
      25'b0001000000000000000000000: n7376 = n7370;
      25'b0000100000000000000000000: n7376 = n7007;
      25'b0000010000000000000000000: n7376 = 1'b0;
      25'b0000001000000000000000000: n7376 = 1'b0;
      25'b0000000100000000000000000: n7376 = 1'b0;
      25'b0000000010000000000000000: n7376 = 1'b0;
      25'b0000000001000000000000000: n7376 = n6768;
      25'b0000000000100000000000000: n7376 = n6677;
      25'b0000000000010000000000000: n7376 = 1'b0;
      25'b0000000000001000000000000: n7376 = 1'b0;
      25'b0000000000000100000000000: n7376 = 1'b0;
      25'b0000000000000010000000000: n7376 = 1'b0;
      25'b0000000000000001000000000: n7376 = n7368;
      25'b0000000000000000100000000: n7376 = n7367;
      25'b0000000000000000010000000: n7376 = n7366;
      25'b0000000000000000001000000: n7376 = 1'b0;
      25'b0000000000000000000100000: n7376 = 1'b0;
      25'b0000000000000000000010000: n7376 = 1'b0;
      25'b0000000000000000000001000: n7376 = 1'b0;
      25'b0000000000000000000000100: n7376 = 1'b0;
      25'b0000000000000000000000010: n7376 = 1'b0;
      25'b0000000000000000000000001: n7376 = 1'b0;
      default: n7376 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7379 = n2485;
      25'b0100000000000000000000000: n7379 = n2485;
      25'b0010000000000000000000000: n7379 = n7149;
      25'b0001000000000000000000000: n7379 = n7079;
      25'b0000100000000000000000000: n7379 = n2485;
      25'b0000010000000000000000000: n7379 = n2485;
      25'b0000001000000000000000000: n7379 = n2485;
      25'b0000000100000000000000000: n7379 = n6864;
      25'b0000000010000000000000000: n7379 = n6820;
      25'b0000000001000000000000000: n7379 = n6771;
      25'b0000000000100000000000000: n7379 = n6680;
      25'b0000000000010000000000000: n7379 = n2485;
      25'b0000000000001000000000000: n7379 = n2485;
      25'b0000000000000100000000000: n7379 = n2485;
      25'b0000000000000010000000000: n7379 = 4'b0010;
      25'b0000000000000001000000000: n7379 = n6540;
      25'b0000000000000000100000000: n7379 = n6484;
      25'b0000000000000000010000000: n7379 = n2485;
      25'b0000000000000000001000000: n7379 = n2485;
      25'b0000000000000000000100000: n7379 = n2485;
      25'b0000000000000000000010000: n7379 = n2485;
      25'b0000000000000000000001000: n7379 = n2485;
      25'b0000000000000000000000100: n7379 = n2485;
      25'b0000000000000000000000010: n7379 = n2485;
      25'b0000000000000000000000001: n7379 = n2485;
      default: n7379 = 4'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7383 = 1'b0;
      25'b0100000000000000000000000: n7383 = 1'b0;
      25'b0010000000000000000000000: n7383 = n7152;
      25'b0001000000000000000000000: n7383 = n7082;
      25'b0000100000000000000000000: n7383 = 1'b0;
      25'b0000010000000000000000000: n7383 = 1'b0;
      25'b0000001000000000000000000: n7383 = 1'b0;
      25'b0000000100000000000000000: n7383 = n6867;
      25'b0000000010000000000000000: n7383 = n6823;
      25'b0000000001000000000000000: n7383 = n6775;
      25'b0000000000100000000000000: n7383 = n6684;
      25'b0000000000010000000000000: n7383 = 1'b0;
      25'b0000000000001000000000000: n7383 = 1'b0;
      25'b0000000000000100000000000: n7383 = 1'b0;
      25'b0000000000000010000000000: n7383 = 1'b1;
      25'b0000000000000001000000000: n7383 = n6543;
      25'b0000000000000000100000000: n7383 = 1'b0;
      25'b0000000000000000010000000: n7383 = 1'b0;
      25'b0000000000000000001000000: n7383 = 1'b0;
      25'b0000000000000000000100000: n7383 = 1'b0;
      25'b0000000000000000000010000: n7383 = 1'b0;
      25'b0000000000000000000001000: n7383 = 1'b0;
      25'b0000000000000000000000100: n7383 = 1'b0;
      25'b0000000000000000000000010: n7383 = 1'b0;
      25'b0000000000000000000000001: n7383 = 1'b0;
      default: n7383 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7386 = 1'b0;
      25'b0100000000000000000000000: n7386 = 1'b0;
      25'b0010000000000000000000000: n7386 = 1'b0;
      25'b0001000000000000000000000: n7386 = 1'b0;
      25'b0000100000000000000000000: n7386 = 1'b0;
      25'b0000010000000000000000000: n7386 = 1'b0;
      25'b0000001000000000000000000: n7386 = 1'b0;
      25'b0000000100000000000000000: n7386 = 1'b0;
      25'b0000000010000000000000000: n7386 = 1'b0;
      25'b0000000001000000000000000: n7386 = 1'b0;
      25'b0000000000100000000000000: n7386 = 1'b0;
      25'b0000000000010000000000000: n7386 = 1'b0;
      25'b0000000000001000000000000: n7386 = 1'b0;
      25'b0000000000000100000000000: n7386 = 1'b0;
      25'b0000000000000010000000000: n7386 = 1'b0;
      25'b0000000000000001000000000: n7386 = n6546;
      25'b0000000000000000100000000: n7386 = 1'b0;
      25'b0000000000000000010000000: n7386 = 1'b0;
      25'b0000000000000000001000000: n7386 = 1'b0;
      25'b0000000000000000000100000: n7386 = 1'b0;
      25'b0000000000000000000010000: n7386 = 1'b0;
      25'b0000000000000000000001000: n7386 = 1'b0;
      25'b0000000000000000000000100: n7386 = 1'b0;
      25'b0000000000000000000000010: n7386 = 1'b0;
      25'b0000000000000000000000001: n7386 = 1'b0;
      default: n7386 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7389 = 3'b111;
      25'b0100000000000000000000000: n7389 = 3'b111;
      25'b0010000000000000000000000: n7389 = n7156;
      25'b0001000000000000000000000: n7389 = n7086;
      25'b0000100000000000000000000: n7389 = n7010;
      25'b0000010000000000000000000: n7389 = n6958;
      25'b0000001000000000000000000: n7389 = n6901;
      25'b0000000100000000000000000: n7389 = n6871;
      25'b0000000010000000000000000: n7389 = n6827;
      25'b0000000001000000000000000: n7389 = 3'b111;
      25'b0000000000100000000000000: n7389 = 3'b111;
      25'b0000000000010000000000000: n7389 = 3'b111;
      25'b0000000000001000000000000: n7389 = 3'b111;
      25'b0000000000000100000000000: n7389 = 3'b111;
      25'b0000000000000010000000000: n7389 = 3'b111;
      25'b0000000000000001000000000: n7389 = n6549;
      25'b0000000000000000100000000: n7389 = n6488;
      25'b0000000000000000010000000: n7389 = n6429;
      25'b0000000000000000001000000: n7389 = n6371;
      25'b0000000000000000000100000: n7389 = 3'b111;
      25'b0000000000000000000010000: n7389 = 3'b111;
      25'b0000000000000000000001000: n7389 = 3'b111;
      25'b0000000000000000000000100: n7389 = 3'b111;
      25'b0000000000000000000000010: n7389 = 3'b111;
      25'b0000000000000000000000001: n7389 = 3'b111;
      default: n7389 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7392 = 1'b0;
      25'b0100000000000000000000000: n7392 = 1'b0;
      25'b0010000000000000000000000: n7392 = n7159;
      25'b0001000000000000000000000: n7392 = n7089;
      25'b0000100000000000000000000: n7392 = n7013;
      25'b0000010000000000000000000: n7392 = n6961;
      25'b0000001000000000000000000: n7392 = 1'b0;
      25'b0000000100000000000000000: n7392 = 1'b0;
      25'b0000000010000000000000000: n7392 = 1'b0;
      25'b0000000001000000000000000: n7392 = 1'b0;
      25'b0000000000100000000000000: n7392 = 1'b0;
      25'b0000000000010000000000000: n7392 = 1'b0;
      25'b0000000000001000000000000: n7392 = 1'b0;
      25'b0000000000000100000000000: n7392 = 1'b0;
      25'b0000000000000010000000000: n7392 = 1'b0;
      25'b0000000000000001000000000: n7392 = 1'b0;
      25'b0000000000000000100000000: n7392 = 1'b0;
      25'b0000000000000000010000000: n7392 = 1'b0;
      25'b0000000000000000001000000: n7392 = 1'b0;
      25'b0000000000000000000100000: n7392 = 1'b0;
      25'b0000000000000000000010000: n7392 = 1'b0;
      25'b0000000000000000000001000: n7392 = 1'b0;
      25'b0000000000000000000000100: n7392 = 1'b0;
      25'b0000000000000000000000010: n7392 = 1'b0;
      25'b0000000000000000000000001: n7392 = 1'b0;
      default: n7392 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7395 = 1'b0;
      25'b0100000000000000000000000: n7395 = 1'b0;
      25'b0010000000000000000000000: n7395 = 1'b0;
      25'b0001000000000000000000000: n7395 = 1'b0;
      25'b0000100000000000000000000: n7395 = 1'b0;
      25'b0000010000000000000000000: n7395 = 1'b0;
      25'b0000001000000000000000000: n7395 = n6904;
      25'b0000000100000000000000000: n7395 = 1'b0;
      25'b0000000010000000000000000: n7395 = 1'b0;
      25'b0000000001000000000000000: n7395 = 1'b0;
      25'b0000000000100000000000000: n7395 = 1'b0;
      25'b0000000000010000000000000: n7395 = 1'b0;
      25'b0000000000001000000000000: n7395 = 1'b0;
      25'b0000000000000100000000000: n7395 = 1'b0;
      25'b0000000000000010000000000: n7395 = 1'b0;
      25'b0000000000000001000000000: n7395 = 1'b0;
      25'b0000000000000000100000000: n7395 = 1'b0;
      25'b0000000000000000010000000: n7395 = 1'b0;
      25'b0000000000000000001000000: n7395 = 1'b0;
      25'b0000000000000000000100000: n7395 = 1'b0;
      25'b0000000000000000000010000: n7395 = 1'b0;
      25'b0000000000000000000001000: n7395 = 1'b0;
      25'b0000000000000000000000100: n7395 = 1'b0;
      25'b0000000000000000000000010: n7395 = 1'b0;
      25'b0000000000000000000000001: n7395 = 1'b0;
      default: n7395 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7398 = 1'b0;
      25'b0100000000000000000000000: n7398 = 1'b0;
      25'b0010000000000000000000000: n7398 = 1'b0;
      25'b0001000000000000000000000: n7398 = 1'b0;
      25'b0000100000000000000000000: n7398 = 1'b0;
      25'b0000010000000000000000000: n7398 = 1'b0;
      25'b0000001000000000000000000: n7398 = n6907;
      25'b0000000100000000000000000: n7398 = 1'b0;
      25'b0000000010000000000000000: n7398 = 1'b0;
      25'b0000000001000000000000000: n7398 = 1'b0;
      25'b0000000000100000000000000: n7398 = 1'b0;
      25'b0000000000010000000000000: n7398 = 1'b0;
      25'b0000000000001000000000000: n7398 = 1'b0;
      25'b0000000000000100000000000: n7398 = 1'b0;
      25'b0000000000000010000000000: n7398 = 1'b0;
      25'b0000000000000001000000000: n7398 = 1'b0;
      25'b0000000000000000100000000: n7398 = 1'b0;
      25'b0000000000000000010000000: n7398 = n6432;
      25'b0000000000000000001000000: n7398 = n6374;
      25'b0000000000000000000100000: n7398 = 1'b0;
      25'b0000000000000000000010000: n7398 = 1'b0;
      25'b0000000000000000000001000: n7398 = 1'b0;
      25'b0000000000000000000000100: n7398 = 1'b0;
      25'b0000000000000000000000010: n7398 = 1'b0;
      25'b0000000000000000000000001: n7398 = 1'b0;
      default: n7398 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7401 = 1'b0;
      25'b0100000000000000000000000: n7401 = 1'b0;
      25'b0010000000000000000000000: n7401 = 1'b0;
      25'b0001000000000000000000000: n7401 = 1'b0;
      25'b0000100000000000000000000: n7401 = 1'b0;
      25'b0000010000000000000000000: n7401 = 1'b0;
      25'b0000001000000000000000000: n7401 = n6910;
      25'b0000000100000000000000000: n7401 = 1'b0;
      25'b0000000010000000000000000: n7401 = 1'b0;
      25'b0000000001000000000000000: n7401 = 1'b0;
      25'b0000000000100000000000000: n7401 = 1'b0;
      25'b0000000000010000000000000: n7401 = 1'b0;
      25'b0000000000001000000000000: n7401 = 1'b0;
      25'b0000000000000100000000000: n7401 = 1'b0;
      25'b0000000000000010000000000: n7401 = 1'b0;
      25'b0000000000000001000000000: n7401 = 1'b0;
      25'b0000000000000000100000000: n7401 = 1'b0;
      25'b0000000000000000010000000: n7401 = n6435;
      25'b0000000000000000001000000: n7401 = n6377;
      25'b0000000000000000000100000: n7401 = 1'b0;
      25'b0000000000000000000010000: n7401 = 1'b0;
      25'b0000000000000000000001000: n7401 = 1'b0;
      25'b0000000000000000000000100: n7401 = 1'b0;
      25'b0000000000000000000000010: n7401 = 1'b0;
      25'b0000000000000000000000001: n7401 = 1'b0;
      default: n7401 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7408 = 3'b000;
      25'b0100000000000000000000000: n7408 = 3'b000;
      25'b0010000000000000000000000: n7408 = 3'b000;
      25'b0001000000000000000000000: n7408 = 3'b000;
      25'b0000100000000000000000000: n7408 = 3'b000;
      25'b0000010000000000000000000: n7408 = 3'b000;
      25'b0000001000000000000000000: n7408 = 3'b000;
      25'b0000000100000000000000000: n7408 = 3'b000;
      25'b0000000010000000000000000: n7408 = 3'b000;
      25'b0000000001000000000000000: n7408 = 3'b000;
      25'b0000000000100000000000000: n7408 = 3'b000;
      25'b0000000000010000000000000: n7408 = 3'b000;
      25'b0000000000001000000000000: n7408 = 3'b000;
      25'b0000000000000100000000000: n7408 = 3'b000;
      25'b0000000000000010000000000: n7408 = 3'b000;
      25'b0000000000000001000000000: n7408 = 3'b000;
      25'b0000000000000000100000000: n7408 = 3'b000;
      25'b0000000000000000010000000: n7408 = 3'b000;
      25'b0000000000000000001000000: n7408 = 3'b000;
      25'b0000000000000000000100000: n7408 = 3'b111;
      25'b0000000000000000000010000: n7408 = 3'b110;
      25'b0000000000000000000001000: n7408 = 3'b101;
      25'b0000000000000000000000100: n7408 = 3'b100;
      25'b0000000000000000000000010: n7408 = 3'b000;
      25'b0000000000000000000000001: n7408 = 3'b000;
      default: n7408 = 3'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7411 = 1'b0;
      25'b0100000000000000000000000: n7411 = 1'b0;
      25'b0010000000000000000000000: n7411 = 1'b0;
      25'b0001000000000000000000000: n7411 = 1'b0;
      25'b0000100000000000000000000: n7411 = 1'b0;
      25'b0000010000000000000000000: n7411 = 1'b0;
      25'b0000001000000000000000000: n7411 = n6913;
      25'b0000000100000000000000000: n7411 = 1'b0;
      25'b0000000010000000000000000: n7411 = 1'b0;
      25'b0000000001000000000000000: n7411 = 1'b0;
      25'b0000000000100000000000000: n7411 = 1'b0;
      25'b0000000000010000000000000: n7411 = 1'b0;
      25'b0000000000001000000000000: n7411 = 1'b0;
      25'b0000000000000100000000000: n7411 = 1'b0;
      25'b0000000000000010000000000: n7411 = 1'b0;
      25'b0000000000000001000000000: n7411 = 1'b0;
      25'b0000000000000000100000000: n7411 = 1'b0;
      25'b0000000000000000010000000: n7411 = 1'b0;
      25'b0000000000000000001000000: n7411 = 1'b0;
      25'b0000000000000000000100000: n7411 = 1'b0;
      25'b0000000000000000000010000: n7411 = 1'b0;
      25'b0000000000000000000001000: n7411 = 1'b0;
      25'b0000000000000000000000100: n7411 = 1'b0;
      25'b0000000000000000000000010: n7411 = 1'b0;
      25'b0000000000000000000000001: n7411 = 1'b0;
      default: n7411 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7414 = 1'b0;
      25'b0100000000000000000000000: n7414 = 1'b0;
      25'b0010000000000000000000000: n7414 = 1'b0;
      25'b0001000000000000000000000: n7414 = 1'b0;
      25'b0000100000000000000000000: n7414 = 1'b0;
      25'b0000010000000000000000000: n7414 = 1'b0;
      25'b0000001000000000000000000: n7414 = 1'b0;
      25'b0000000100000000000000000: n7414 = 1'b0;
      25'b0000000010000000000000000: n7414 = 1'b0;
      25'b0000000001000000000000000: n7414 = 1'b0;
      25'b0000000000100000000000000: n7414 = 1'b0;
      25'b0000000000010000000000000: n7414 = 1'b0;
      25'b0000000000001000000000000: n7414 = 1'b0;
      25'b0000000000000100000000000: n7414 = 1'b0;
      25'b0000000000000010000000000: n7414 = 1'b0;
      25'b0000000000000001000000000: n7414 = 1'b0;
      25'b0000000000000000100000000: n7414 = n6491;
      25'b0000000000000000010000000: n7414 = 1'b0;
      25'b0000000000000000001000000: n7414 = 1'b0;
      25'b0000000000000000000100000: n7414 = 1'b0;
      25'b0000000000000000000010000: n7414 = 1'b0;
      25'b0000000000000000000001000: n7414 = 1'b0;
      25'b0000000000000000000000100: n7414 = 1'b0;
      25'b0000000000000000000000010: n7414 = 1'b0;
      25'b0000000000000000000000001: n7414 = 1'b0;
      default: n7414 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7417 = 1'b0;
      25'b0100000000000000000000000: n7417 = 1'b0;
      25'b0010000000000000000000000: n7417 = 1'b0;
      25'b0001000000000000000000000: n7417 = 1'b0;
      25'b0000100000000000000000000: n7417 = 1'b0;
      25'b0000010000000000000000000: n7417 = 1'b0;
      25'b0000001000000000000000000: n7417 = 1'b0;
      25'b0000000100000000000000000: n7417 = 1'b0;
      25'b0000000010000000000000000: n7417 = 1'b0;
      25'b0000000001000000000000000: n7417 = 1'b0;
      25'b0000000000100000000000000: n7417 = 1'b0;
      25'b0000000000010000000000000: n7417 = 1'b0;
      25'b0000000000001000000000000: n7417 = 1'b0;
      25'b0000000000000100000000000: n7417 = 1'b0;
      25'b0000000000000010000000000: n7417 = 1'b0;
      25'b0000000000000001000000000: n7417 = n6552;
      25'b0000000000000000100000000: n7417 = 1'b0;
      25'b0000000000000000010000000: n7417 = 1'b0;
      25'b0000000000000000001000000: n7417 = 1'b0;
      25'b0000000000000000000100000: n7417 = 1'b0;
      25'b0000000000000000000010000: n7417 = 1'b0;
      25'b0000000000000000000001000: n7417 = 1'b0;
      25'b0000000000000000000000100: n7417 = 1'b0;
      25'b0000000000000000000000010: n7417 = 1'b0;
      25'b0000000000000000000000001: n7417 = 1'b0;
      default: n7417 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7420 = 1'b0;
      25'b0100000000000000000000000: n7420 = 1'b0;
      25'b0010000000000000000000000: n7420 = n7162;
      25'b0001000000000000000000000: n7420 = n7092;
      25'b0000100000000000000000000: n7420 = 1'b0;
      25'b0000010000000000000000000: n7420 = 1'b0;
      25'b0000001000000000000000000: n7420 = 1'b0;
      25'b0000000100000000000000000: n7420 = 1'b0;
      25'b0000000010000000000000000: n7420 = 1'b0;
      25'b0000000001000000000000000: n7420 = 1'b0;
      25'b0000000000100000000000000: n7420 = 1'b0;
      25'b0000000000010000000000000: n7420 = 1'b0;
      25'b0000000000001000000000000: n7420 = 1'b0;
      25'b0000000000000100000000000: n7420 = 1'b0;
      25'b0000000000000010000000000: n7420 = 1'b0;
      25'b0000000000000001000000000: n7420 = 1'b0;
      25'b0000000000000000100000000: n7420 = 1'b0;
      25'b0000000000000000010000000: n7420 = 1'b0;
      25'b0000000000000000001000000: n7420 = 1'b0;
      25'b0000000000000000000100000: n7420 = 1'b0;
      25'b0000000000000000000010000: n7420 = 1'b0;
      25'b0000000000000000000001000: n7420 = 1'b0;
      25'b0000000000000000000000100: n7420 = 1'b0;
      25'b0000000000000000000000010: n7420 = 1'b0;
      25'b0000000000000000000000001: n7420 = 1'b0;
      default: n7420 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7423 = 1'b0;
      25'b0100000000000000000000000: n7423 = 1'b0;
      25'b0010000000000000000000000: n7423 = 1'b0;
      25'b0001000000000000000000000: n7423 = 1'b0;
      25'b0000100000000000000000000: n7423 = 1'b0;
      25'b0000010000000000000000000: n7423 = 1'b0;
      25'b0000001000000000000000000: n7423 = 1'b0;
      25'b0000000100000000000000000: n7423 = 1'b0;
      25'b0000000010000000000000000: n7423 = n6830;
      25'b0000000001000000000000000: n7423 = 1'b0;
      25'b0000000000100000000000000: n7423 = 1'b0;
      25'b0000000000010000000000000: n7423 = 1'b0;
      25'b0000000000001000000000000: n7423 = 1'b0;
      25'b0000000000000100000000000: n7423 = 1'b0;
      25'b0000000000000010000000000: n7423 = 1'b0;
      25'b0000000000000001000000000: n7423 = 1'b0;
      25'b0000000000000000100000000: n7423 = 1'b0;
      25'b0000000000000000010000000: n7423 = 1'b0;
      25'b0000000000000000001000000: n7423 = 1'b0;
      25'b0000000000000000000100000: n7423 = 1'b0;
      25'b0000000000000000000010000: n7423 = 1'b0;
      25'b0000000000000000000001000: n7423 = 1'b0;
      25'b0000000000000000000000100: n7423 = 1'b0;
      25'b0000000000000000000000010: n7423 = 1'b0;
      25'b0000000000000000000000001: n7423 = 1'b0;
      default: n7423 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7426 = 1'b0;
      25'b0100000000000000000000000: n7426 = 1'b0;
      25'b0010000000000000000000000: n7426 = 1'b0;
      25'b0001000000000000000000000: n7426 = 1'b0;
      25'b0000100000000000000000000: n7426 = 1'b0;
      25'b0000010000000000000000000: n7426 = 1'b0;
      25'b0000001000000000000000000: n7426 = 1'b0;
      25'b0000000100000000000000000: n7426 = n6874;
      25'b0000000010000000000000000: n7426 = 1'b0;
      25'b0000000001000000000000000: n7426 = 1'b0;
      25'b0000000000100000000000000: n7426 = 1'b0;
      25'b0000000000010000000000000: n7426 = 1'b0;
      25'b0000000000001000000000000: n7426 = 1'b0;
      25'b0000000000000100000000000: n7426 = 1'b0;
      25'b0000000000000010000000000: n7426 = 1'b0;
      25'b0000000000000001000000000: n7426 = 1'b0;
      25'b0000000000000000100000000: n7426 = 1'b0;
      25'b0000000000000000010000000: n7426 = 1'b0;
      25'b0000000000000000001000000: n7426 = 1'b0;
      25'b0000000000000000000100000: n7426 = 1'b0;
      25'b0000000000000000000010000: n7426 = 1'b0;
      25'b0000000000000000000001000: n7426 = 1'b0;
      25'b0000000000000000000000100: n7426 = 1'b0;
      25'b0000000000000000000000010: n7426 = 1'b0;
      25'b0000000000000000000000001: n7426 = 1'b0;
      default: n7426 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7429 = 1'b0;
      25'b0100000000000000000000000: n7429 = 1'b0;
      25'b0010000000000000000000000: n7429 = 1'b0;
      25'b0001000000000000000000000: n7429 = 1'b0;
      25'b0000100000000000000000000: n7429 = 1'b0;
      25'b0000010000000000000000000: n7429 = n6964;
      25'b0000001000000000000000000: n7429 = 1'b0;
      25'b0000000100000000000000000: n7429 = 1'b0;
      25'b0000000010000000000000000: n7429 = 1'b0;
      25'b0000000001000000000000000: n7429 = 1'b0;
      25'b0000000000100000000000000: n7429 = 1'b0;
      25'b0000000000010000000000000: n7429 = 1'b0;
      25'b0000000000001000000000000: n7429 = 1'b0;
      25'b0000000000000100000000000: n7429 = 1'b0;
      25'b0000000000000010000000000: n7429 = 1'b0;
      25'b0000000000000001000000000: n7429 = 1'b0;
      25'b0000000000000000100000000: n7429 = 1'b0;
      25'b0000000000000000010000000: n7429 = 1'b0;
      25'b0000000000000000001000000: n7429 = 1'b0;
      25'b0000000000000000000100000: n7429 = 1'b0;
      25'b0000000000000000000010000: n7429 = 1'b0;
      25'b0000000000000000000001000: n7429 = 1'b0;
      25'b0000000000000000000000100: n7429 = 1'b0;
      25'b0000000000000000000000010: n7429 = 1'b0;
      25'b0000000000000000000000001: n7429 = 1'b0;
      default: n7429 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7432 = 1'b0;
      25'b0100000000000000000000000: n7432 = n7217;
      25'b0010000000000000000000000: n7432 = 1'b0;
      25'b0001000000000000000000000: n7432 = 1'b0;
      25'b0000100000000000000000000: n7432 = 1'b0;
      25'b0000010000000000000000000: n7432 = 1'b0;
      25'b0000001000000000000000000: n7432 = 1'b0;
      25'b0000000100000000000000000: n7432 = 1'b0;
      25'b0000000010000000000000000: n7432 = 1'b0;
      25'b0000000001000000000000000: n7432 = 1'b0;
      25'b0000000000100000000000000: n7432 = 1'b0;
      25'b0000000000010000000000000: n7432 = 1'b0;
      25'b0000000000001000000000000: n7432 = 1'b0;
      25'b0000000000000100000000000: n7432 = 1'b0;
      25'b0000000000000010000000000: n7432 = 1'b0;
      25'b0000000000000001000000000: n7432 = 1'b0;
      25'b0000000000000000100000000: n7432 = 1'b0;
      25'b0000000000000000010000000: n7432 = 1'b0;
      25'b0000000000000000001000000: n7432 = 1'b0;
      25'b0000000000000000000100000: n7432 = 1'b0;
      25'b0000000000000000000010000: n7432 = 1'b0;
      25'b0000000000000000000001000: n7432 = 1'b0;
      25'b0000000000000000000000100: n7432 = 1'b0;
      25'b0000000000000000000000010: n7432 = 1'b0;
      25'b0000000000000000000000001: n7432 = 1'b0;
      default: n7432 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7435 = n7270;
      25'b0100000000000000000000000: n7435 = n7219;
      25'b0010000000000000000000000: n7435 = 1'b0;
      25'b0001000000000000000000000: n7435 = 1'b0;
      25'b0000100000000000000000000: n7435 = 1'b0;
      25'b0000010000000000000000000: n7435 = 1'b0;
      25'b0000001000000000000000000: n7435 = 1'b0;
      25'b0000000100000000000000000: n7435 = 1'b0;
      25'b0000000010000000000000000: n7435 = 1'b0;
      25'b0000000001000000000000000: n7435 = 1'b0;
      25'b0000000000100000000000000: n7435 = 1'b0;
      25'b0000000000010000000000000: n7435 = 1'b0;
      25'b0000000000001000000000000: n7435 = 1'b0;
      25'b0000000000000100000000000: n7435 = 1'b0;
      25'b0000000000000010000000000: n7435 = 1'b0;
      25'b0000000000000001000000000: n7435 = 1'b0;
      25'b0000000000000000100000000: n7435 = 1'b0;
      25'b0000000000000000010000000: n7435 = 1'b0;
      25'b0000000000000000001000000: n7435 = 1'b0;
      25'b0000000000000000000100000: n7435 = 1'b0;
      25'b0000000000000000000010000: n7435 = 1'b0;
      25'b0000000000000000000001000: n7435 = 1'b0;
      25'b0000000000000000000000100: n7435 = 1'b0;
      25'b0000000000000000000000010: n7435 = 1'b0;
      25'b0000000000000000000000001: n7435 = 1'b0;
      default: n7435 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7438 = 2'b00;
      25'b0100000000000000000000000: n7438 = 2'b00;
      25'b0010000000000000000000000: n7438 = n7165;
      25'b0001000000000000000000000: n7438 = n7095;
      25'b0000100000000000000000000: n7438 = n7016;
      25'b0000010000000000000000000: n7438 = n6967;
      25'b0000001000000000000000000: n7438 = 2'b00;
      25'b0000000100000000000000000: n7438 = 2'b00;
      25'b0000000010000000000000000: n7438 = 2'b00;
      25'b0000000001000000000000000: n7438 = n6778;
      25'b0000000000100000000000000: n7438 = n6687;
      25'b0000000000010000000000000: n7438 = 2'b00;
      25'b0000000000001000000000000: n7438 = 2'b00;
      25'b0000000000000100000000000: n7438 = 2'b00;
      25'b0000000000000010000000000: n7438 = 2'b00;
      25'b0000000000000001000000000: n7438 = 2'b00;
      25'b0000000000000000100000000: n7438 = 2'b00;
      25'b0000000000000000010000000: n7438 = 2'b00;
      25'b0000000000000000001000000: n7438 = 2'b00;
      25'b0000000000000000000100000: n7438 = 2'b00;
      25'b0000000000000000000010000: n7438 = 2'b00;
      25'b0000000000000000000001000: n7438 = 2'b00;
      25'b0000000000000000000000100: n7438 = 2'b00;
      25'b0000000000000000000000010: n7438 = 2'b00;
      25'b0000000000000000000000001: n7438 = 2'b00;
      default: n7438 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7444 = 2'b11;
      25'b0100000000000000000000000: n7444 = 2'b11;
      25'b0010000000000000000000000: n7444 = 2'b11;
      25'b0001000000000000000000000: n7444 = 2'b11;
      25'b0000100000000000000000000: n7444 = 2'b11;
      25'b0000010000000000000000000: n7444 = 2'b11;
      25'b0000001000000000000000000: n7444 = 2'b11;
      25'b0000000100000000000000000: n7444 = 2'b11;
      25'b0000000010000000000000000: n7444 = 2'b11;
      25'b0000000001000000000000000: n7444 = 2'b11;
      25'b0000000000100000000000000: n7444 = 2'b11;
      25'b0000000000010000000000000: n7444 = 2'b10;
      25'b0000000000001000000000000: n7444 = 2'b01;
      25'b0000000000000100000000000: n7444 = 2'b00;
      25'b0000000000000010000000000: n7444 = 2'b11;
      25'b0000000000000001000000000: n7444 = 2'b11;
      25'b0000000000000000100000000: n7444 = 2'b11;
      25'b0000000000000000010000000: n7444 = 2'b11;
      25'b0000000000000000001000000: n7444 = 2'b11;
      25'b0000000000000000000100000: n7444 = 2'b11;
      25'b0000000000000000000010000: n7444 = 2'b11;
      25'b0000000000000000000001000: n7444 = 2'b11;
      25'b0000000000000000000000100: n7444 = 2'b11;
      25'b0000000000000000000000010: n7444 = 2'b11;
      25'b0000000000000000000000001: n7444 = 2'b11;
      default: n7444 = 2'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7447 = n7272;
      25'b0100000000000000000000000: n7447 = n7221;
      25'b0010000000000000000000000: n7447 = n7168;
      25'b0001000000000000000000000: n7447 = n7098;
      25'b0000100000000000000000000: n7447 = 1'b0;
      25'b0000010000000000000000000: n7447 = 1'b0;
      25'b0000001000000000000000000: n7447 = 1'b0;
      25'b0000000100000000000000000: n7447 = n6877;
      25'b0000000010000000000000000: n7447 = n6833;
      25'b0000000001000000000000000: n7447 = n6782;
      25'b0000000000100000000000000: n7447 = n6691;
      25'b0000000000010000000000000: n7447 = 1'b0;
      25'b0000000000001000000000000: n7447 = 1'b0;
      25'b0000000000000100000000000: n7447 = 1'b0;
      25'b0000000000000010000000000: n7447 = 1'b0;
      25'b0000000000000001000000000: n7447 = n6556;
      25'b0000000000000000100000000: n7447 = n6494;
      25'b0000000000000000010000000: n7447 = 1'b0;
      25'b0000000000000000001000000: n7447 = 1'b0;
      25'b0000000000000000000100000: n7447 = 1'b0;
      25'b0000000000000000000010000: n7447 = 1'b0;
      25'b0000000000000000000001000: n7447 = 1'b0;
      25'b0000000000000000000000100: n7447 = 1'b0;
      25'b0000000000000000000000010: n7447 = 1'b0;
      25'b0000000000000000000000001: n7447 = 1'b0;
      default: n7447 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7450 = 1'b0;
      25'b0100000000000000000000000: n7450 = 1'b0;
      25'b0010000000000000000000000: n7450 = n7171;
      25'b0001000000000000000000000: n7450 = n7101;
      25'b0000100000000000000000000: n7450 = n7019;
      25'b0000010000000000000000000: n7450 = 1'b0;
      25'b0000001000000000000000000: n7450 = 1'b0;
      25'b0000000100000000000000000: n7450 = n6880;
      25'b0000000010000000000000000: n7450 = n6836;
      25'b0000000001000000000000000: n7450 = 1'b0;
      25'b0000000000100000000000000: n7450 = 1'b0;
      25'b0000000000010000000000000: n7450 = 1'b0;
      25'b0000000000001000000000000: n7450 = 1'b0;
      25'b0000000000000100000000000: n7450 = 1'b0;
      25'b0000000000000010000000000: n7450 = 1'b0;
      25'b0000000000000001000000000: n7450 = 1'b0;
      25'b0000000000000000100000000: n7450 = n6497;
      25'b0000000000000000010000000: n7450 = n6439;
      25'b0000000000000000001000000: n7450 = 1'b0;
      25'b0000000000000000000100000: n7450 = 1'b0;
      25'b0000000000000000000010000: n7450 = 1'b0;
      25'b0000000000000000000001000: n7450 = 1'b0;
      25'b0000000000000000000000100: n7450 = 1'b0;
      25'b0000000000000000000000010: n7450 = 1'b0;
      25'b0000000000000000000000001: n7450 = 1'b0;
      default: n7450 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  always @*
    case (n7278)
      25'b1000000000000000000000000: n7453 = 1'b0;
      25'b0100000000000000000000000: n7453 = 1'b0;
      25'b0010000000000000000000000: n7453 = 1'b0;
      25'b0001000000000000000000000: n7453 = 1'b0;
      25'b0000100000000000000000000: n7453 = 1'b0;
      25'b0000010000000000000000000: n7453 = 1'b0;
      25'b0000001000000000000000000: n7453 = 1'b0;
      25'b0000000100000000000000000: n7453 = n6883;
      25'b0000000010000000000000000: n7453 = n6839;
      25'b0000000001000000000000000: n7453 = n6786;
      25'b0000000000100000000000000: n7453 = n6695;
      25'b0000000000010000000000000: n7453 = 1'b0;
      25'b0000000000001000000000000: n7453 = 1'b0;
      25'b0000000000000100000000000: n7453 = 1'b0;
      25'b0000000000000010000000000: n7453 = 1'b0;
      25'b0000000000000001000000000: n7453 = n6560;
      25'b0000000000000000100000000: n7453 = n6500;
      25'b0000000000000000010000000: n7453 = 1'b0;
      25'b0000000000000000001000000: n7453 = 1'b0;
      25'b0000000000000000000100000: n7453 = 1'b0;
      25'b0000000000000000000010000: n7453 = 1'b0;
      25'b0000000000000000000001000: n7453 = 1'b0;
      25'b0000000000000000000000100: n7453 = 1'b0;
      25'b0000000000000000000000010: n7453 = 1'b0;
      25'b0000000000000000000000001: n7453 = 1'b0;
      default: n7453 = 1'bX;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  assign n7454 = {n5798, n4710};
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7455 = n5776;
      2'b01: n7455 = n4464;
      default: n7455 = n7294;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7457 = n5778;
      2'b01: n7457 = n4469;
      default: n7457 = n7300;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7459 = 2'b00;
      2'b01: n7459 = n4475;
      default: n7459 = 2'b00;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7462 = 1'b0;
      2'b01: n7462 = n4478;
      default: n7462 = n7303;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7465 = 1'b0;
      2'b01: n7465 = n4481;
      default: n7465 = n7306;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  assign n7467 = n7312[1:0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7469 = 2'b00;
      2'b01: n7469 = n4493;
      default: n7469 = n7467;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  assign n7470 = n4505[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:1773:25 */
  assign n7471 = n7312[2]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7473 = 1'b0;
      2'b01: n7473 = n7470;
      default: n7473 = n7471;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:274:17 */
  assign n7474 = n4505[1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7476 = 1'b0;
      2'b01: n7476 = n7474;
      default: n7476 = n7318;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7480 = n5781;
      2'b01: n7480 = n4514;
      default: n7480 = n7321;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7483 = 1'b0;
      2'b01: n7483 = n4517;
      default: n7483 = n7325;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7485 = n4711;
      2'b01: n7485 = n4520;
      default: n7485 = n7331;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7487 = 1'b0;
      2'b01: n7487 = n4523;
      default: n7487 = n7337;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  assign n7490 = n5783[0]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7491 = n7490;
      2'b01: n7491 = n4548;
      default: n7491 = n7351;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:1559:25 */
  assign n7492 = n5783[2:1]; // extract
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7493 = n7492;
      2'b01: n7493 = n4573;
      default: n7493 = n7365;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7495 = 1'b0;
      2'b01: n7495 = n4592;
      default: n7495 = n7376;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7499 = n5785;
      2'b01: n7499 = n4598;
      default: n7499 = n7379;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7500 = n5788;
      2'b01: n7500 = n4606;
      default: n7500 = n7383;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7503 = 1'b0;
      2'b01: n7503 = n4610;
      default: n7503 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7506 = 1'b0;
      2'b01: n7506 = n4615;
      default: n7506 = n7386;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7509 = 1'b0;
      2'b01: n7509 = n4618;
      default: n7509 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7511 = n5790;
      2'b01: n7511 = n4621;
      default: n7511 = n7389;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7514 = 1'b0;
      2'b01: n7514 = n4624;
      default: n7514 = n7392;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7517 = 1'b0;
      2'b01: n7517 = n4627;
      default: n7517 = n7395;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7520 = 1'b0;
      2'b01: n7520 = n4630;
      default: n7520 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7523 = 1'b0;
      2'b01: n7523 = n4634;
      default: n7523 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7526 = 1'b0;
      2'b01: n7526 = n4637;
      default: n7526 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7529 = 1'b0;
      2'b01: n7529 = n4640;
      default: n7529 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7532 = 1'b0;
      2'b01: n7532 = n4643;
      default: n7532 = n7398;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7535 = 1'b0;
      2'b01: n7535 = n4646;
      default: n7535 = n7401;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7538 = 1'b0;
      2'b01: n7538 = n4650;
      default: n7538 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7541 = 3'b000;
      2'b01: n7541 = 3'b000;
      default: n7541 = n7408;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7544 = 1'b0;
      2'b01: n7544 = n4654;
      default: n7544 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7547 = 1'b0;
      2'b01: n7547 = n4658;
      default: n7547 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7550 = 1'b0;
      2'b01: n7550 = n4662;
      default: n7550 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7553 = 1'b0;
      2'b01: n7553 = n4666;
      default: n7553 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7556 = 1'b0;
      2'b01: n7556 = n4669;
      default: n7556 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7559 = 1'b0;
      2'b01: n7559 = n4672;
      default: n7559 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7562 = 1'b0;
      2'b01: n7562 = n4676;
      default: n7562 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7565 = 1'b0;
      2'b01: n7565 = n4680;
      default: n7565 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7568 = 1'b0;
      2'b01: n7568 = n4684;
      default: n7568 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7571 = 1'b0;
      2'b01: n7571 = 1'b0;
      default: n7571 = n7411;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7574 = 1'b0;
      2'b01: n7574 = 1'b0;
      default: n7574 = n7414;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7577 = 1'b0;
      2'b01: n7577 = 1'b0;
      default: n7577 = n7417;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7580 = 1'b0;
      2'b01: n7580 = 1'b0;
      default: n7580 = n7420;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7583 = 1'b0;
      2'b01: n7583 = 1'b0;
      default: n7583 = n7423;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7586 = 1'b0;
      2'b01: n7586 = 1'b0;
      default: n7586 = n7426;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7589 = 1'b0;
      2'b01: n7589 = 1'b0;
      default: n7589 = n7429;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7592 = 1'b0;
      2'b01: n7592 = 1'b0;
      default: n7592 = n7432;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7595 = 1'b0;
      2'b01: n7595 = 1'b0;
      default: n7595 = n7435;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7598 = 2'b00;
      2'b01: n7598 = n4687;
      default: n7598 = n7438;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7601 = 1'b0;
      2'b01: n7601 = n4691;
      default: n7601 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7604 = 1'b0;
      2'b01: n7604 = n4695;
      default: n7604 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7607 = 2'b11;
      2'b01: n7607 = 2'b11;
      default: n7607 = n7444;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7610 = 1'b0;
      2'b01: n7610 = n4699;
      default: n7610 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7613 = 1'b0;
      2'b01: n7613 = n4702;
      default: n7613 = n7447;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7615 = n5793;
      2'b01: n7615 = n4705;
      default: n7615 = n7450;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7618 = 1'b0;
      2'b01: n7618 = n4708;
      default: n7618 = n7453;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:265:17 */
  always @*
    case (n7454)
      2'b10: n7621 = n5796;
      2'b01: n7621 = 1'b0;
      default: n7621 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:35 */
  assign n7624 = mcycle == 3'b110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2262:40 */
  assign n7626 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2262:60 */
  assign n7628 = ir == 8'b11001011;
  /*# upstream/rtl/T80/T80_MCode.vhd:2262:53 */
  assign n7629 = n7626 | n7628;
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:25 */
  assign n7631 = n7642 ? 3'b111 : n7511;
  /*# upstream/rtl/T80/T80_MCode.vhd:2265:45 */
  assign n7633 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2265:66 */
  assign n7635 = iset == 2'b01;
  /*# upstream/rtl/T80/T80_MCode.vhd:2265:58 */
  assign n7636 = n7633 | n7635;
  /*# upstream/rtl/T80/T80_MCode.vhd:2265:36 */
  assign n7637 = ~n7636;
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:25 */
  assign n7639 = n7643 ? 1'b1 : n7618;
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:25 */
  assign n7641 = n7624 ? 1'b1 : n7462;
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:25 */
  assign n7642 = n7629 & n7624;
  /*# upstream/rtl/T80/T80_MCode.vhd:2254:25 */
  assign n7643 = n7637 & n7624;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:35 */
  assign n7645 = mcycle == 3'b111;
  /*# upstream/rtl/T80/T80_MCode.vhd:2273:41 */
  assign n7647 = iset != 2'b01;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7649 = n7666 ? 3'b010 : n7631;
  /*# upstream/rtl/T80/T80_MCode.vhd:2278:40 */
  assign n7652 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80_MCode.vhd:2278:61 */
  assign n7654 = iset == 2'b01;
  /*# upstream/rtl/T80/T80_MCode.vhd:2278:53 */
  assign n7655 = n7652 | n7654;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7657 = n7662 ? 1'b1 : n7641;
  /*# upstream/rtl/T80/T80_MCode.vhd:2278:33 */
  assign n7659 = n7655 ? n7613 : 1'b1;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7661 = n7645 ? 3'b101 : n7457;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7662 = n7655 & n7645;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7663 = {1'b0, n2476};
  /*# upstream/rtl/T80/T80_MCode.vhd:109:7 */
  assign n7664 = {n7495, n7493, n7491};
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7665 = n7645 ? n7663 : n7664;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7666 = n7647 & n7645;
  /*# upstream/rtl/T80/T80_MCode.vhd:2269:25 */
  assign n7667 = n7645 ? n7659 : n7613;
  /*# upstream/rtl/T80/T80_MCode.vhd:105:7 */
  assign n7671 = {n7476, n7473, n7469};
  /*# upstream/rtl/T80/T80_MCode.vhd:108:7 */
  assign n7672 = {n7487, n7485};
endmodule

module t80_Brtl_0_1_0_1_2_3_4_5_6_7
  (input  reset_n,
   input  clk_n,
   input  cen,
   input  wait_n,
   input  int_n,
   input  nmi_n,
   input  busrq_n,
   output m1_n,
   output iorq,
   output noread,
   output write,
   output rfsh_n,
   output halt_n,
   output busak_n,
   output [15:0] a,
   input  [7:0] dinst,
   input  [7:0] di,
   output [7:0] \do ,
   output [2:0] mc,
   output [2:0] ts,
   output intcycle_n,
   output inte,
   output stop,
   input  r800_mode,
   input  out0,
   output [211:0] \reg ,
   input  dirset,
   input  [211:0] dir);
  wire [7:0] acc;
  wire [7:0] f;
  wire [7:0] ap;
  wire [7:0] fp;
  wire [7:0] i;
  wire [7:0] r;
  wire [15:0] sp;
  wire [15:0] pc;
  wire [7:0] regdih;
  wire [7:0] regdil;
  wire [15:0] regbusa;
  wire [15:0] regbusb;
  wire [15:0] regbusc;
  wire [2:0] regaddra_r;
  wire [2:0] regaddra;
  wire [2:0] regaddrb_r;
  wire [2:0] regaddrb;
  wire [2:0] regaddrc;
  wire regweh;
  wire regwel;
  wire alternate;
  wire [15:0] wz;
  wire [15:0] tmpaddr2;
  wire [7:0] ir;
  wire [1:0] iset;
  wire [15:0] regbusa_r;
  wire [31:0] mulu_prod32;
  wire [31:0] mulu_tmp;
  wire [15:0] mulu_fakt1;
  wire [15:0] id16;
  wire [7:0] save_mux;
  wire [2:0] tstate;
  wire [2:0] mcycle;
  wire inte_ff1;
  wire inte_ff2;
  wire halt_ff;
  reg busreq_s;
  reg busack;
  wire clken;
  wire nmi_s;
  wire [1:0] istatus;
  wire [7:0] di_reg;
  wire t_res;
  wire [1:0] xy_state;
  wire [2:0] pre_xy_f_m;
  wire nextis_xy_fetch;
  wire xy_ind;
  wire no_btr;
  wire btr_r;
  wire btr_r2;
  wire auto_wait;
  wire auto_wait_t1;
  wire auto_wait_t2;
  wire incdecz;
  wire [7:0] last_b;
  wire [7:0] q_reg;
  wire [7:0] f_last;
  wire [7:0] busb;
  wire [7:0] busa;
  wire [7:0] alu_q;
  wire [7:0] f_out;
  wire [4:0] read_to_reg_r;
  wire arith16_r;
  wire z16_r;
  wire [3:0] alu_op_r;
  wire save_alu_r;
  wire preservec_r;
  wire [2:0] mcycles;
  wire [2:0] mcycles_d;
  wire [2:0] tstates;
  wire intcycle;
  wire nmicycle;
  wire inc_pc;
  wire inc_wz;
  wire [3:0] incdec_16;
  wire [1:0] prefix;
  wire read_to_acc;
  wire read_to_reg;
  wire [3:0] set_busb_to;
  wire [3:0] set_busa_to;
  wire [3:0] alu_op;
  wire save_alu;
  wire rot_akku;
  wire preservec;
  wire arith16;
  wire [2:0] set_addr_to;
  wire jump;
  wire jumpe;
  wire jumpxy;
  wire call;
  wire rstp;
  wire ldz;
  wire ldw;
  wire ldsphl;
  wire ldhlsp;
  wire addspdd;
  wire iorq_i;
  wire [2:0] special_ld;
  wire exchangedh;
  wire exchangerp;
  wire exchangeaf;
  wire exchangers;
  wire exchangewh;
  wire i_djnz;
  wire i_cpl;
  wire i_ccf;
  wire i_scf;
  wire i_retn;
  wire i_bt;
  wire i_bc;
  wire i_btr;
  wire i_rld;
  wire i_rrd;
  wire i_rxdd;
  wire i_inrc;
  wire i_mulub;
  wire i_mulu;
  wire [1:0] setwz;
  wire setdi;
  wire setei;
  wire [1:0] imode;
  wire halt;
  wire xybit_undoc;
  wire no_pc;
  wire [127:0] dor;
  wire [1:0] n209;
  wire [3:0] n210;
  wire [131:0] n211;
  wire [147:0] n212;
  wire [163:0] n213;
  wire [171:0] n214;
  wire [179:0] n215;
  wire [187:0] n216;
  wire [195:0] n217;
  wire [203:0] n218;
  wire [211:0] n219;
  wire n220;
  wire [211:0] n221;
  wire [1:0] n222;
  wire [3:0] n223;
  wire [15:0] n224;
  wire [19:0] n225;
  wire [47:0] n226;
  wire [67:0] n227;
  wire [15:0] n228;
  wire [83:0] n229;
  wire [47:0] n230;
  wire [131:0] n231;
  wire [147:0] n232;
  wire [163:0] n233;
  wire [171:0] n234;
  wire [179:0] n235;
  wire [187:0] n236;
  wire [195:0] n237;
  wire [203:0] n238;
  wire [211:0] n239;
  wire [2:0] mcode_n240;
  wire [2:0] mcode_n241;
  wire [1:0] mcode_n242;
  wire mcode_n243;
  wire mcode_n244;
  wire [3:0] mcode_n245;
  wire mcode_n246;
  wire mcode_n247;
  wire [3:0] mcode_n248;
  wire [3:0] mcode_n249;
  wire [3:0] mcode_n250;
  wire mcode_n251;
  wire mcode_n252;
  wire mcode_n253;
  wire mcode_n254;
  wire [2:0] mcode_n255;
  wire mcode_n256;
  wire mcode_n257;
  wire mcode_n258;
  wire mcode_n259;
  wire mcode_n260;
  wire mcode_n261;
  wire mcode_n262;
  wire mcode_n263;
  wire mcode_n264;
  wire mcode_n265;
  wire mcode_n266;
  wire [2:0] mcode_n267;
  wire mcode_n268;
  wire mcode_n269;
  wire mcode_n270;
  wire mcode_n271;
  wire mcode_n272;
  wire mcode_n273;
  wire mcode_n274;
  wire mcode_n275;
  wire mcode_n276;
  wire mcode_n277;
  wire mcode_n278;
  wire mcode_n279;
  wire mcode_n280;
  wire mcode_n281;
  wire mcode_n282;
  wire mcode_n283;
  wire mcode_n284;
  wire mcode_n285;
  wire [1:0] mcode_n286;
  wire mcode_n287;
  wire mcode_n288;
  wire [1:0] mcode_n289;
  wire mcode_n290;
  wire mcode_n291;
  wire mcode_n292;
  wire mcode_n293;
  wire mcode_n294;
  wire [5:0] n405;
  wire [7:0] alu_n406;
  wire [7:0] alu_n407;
  wire n412;
  wire n413;
  wire n415;
  wire n416;
  wire n420;
  wire n421;
  wire n422;
  wire n424;
  wire n426;
  wire n428;
  wire n429;
  wire n430;
  wire n432;
  wire n434;
  wire n435;
  wire n436;
  wire n437;
  wire n438;
  wire [7:0] n440;
  wire n441;
  wire [7:0] n442;
  wire n450;
  wire [7:0] n452;
  wire [7:0] n453;
  wire [7:0] n454;
  wire [7:0] n455;
  wire [7:0] n456;
  wire [7:0] n457;
  wire [15:0] n458;
  wire [15:0] n459;
  wire [15:0] n460;
  wire [1:0] n461;
  wire n463;
  wire n464;
  wire n466;
  wire n467;
  wire [7:0] n468;
  wire [8:0] n470;
  wire [8:0] n472;
  wire [8:0] n473;
  wire [3:0] n474;
  wire [4:0] n476;
  wire [3:0] n477;
  wire [4:0] n479;
  wire [4:0] n480;
  wire n483;
  wire n484;
  wire [1:0] n485;
  wire [1:0] n486;
  wire [1:0] n487;
  wire n488;
  wire n489;
  wire n490;
  wire n491;
  wire n495;
  wire n496;
  wire [7:0] n497;
  wire [8:0] n499;
  wire [8:0] n501;
  wire [8:0] n502;
  wire [3:0] n503;
  wire [4:0] n505;
  wire [3:0] n506;
  wire [4:0] n508;
  wire [4:0] n509;
  wire n512;
  wire n513;
  wire [1:0] n514;
  wire [1:0] n515;
  wire n516;
  wire n517;
  wire n521;
  wire [1:0] n522;
  wire n524;
  wire n525;
  wire n526;
  wire n527;
  wire n528;
  wire n529;
  wire n531;
  wire n532;
  wire n535;
  wire n537;
  wire n538;
  wire n539;
  wire n540;
  wire n542;
  wire n543;
  wire [6:0] n544;
  wire [6:0] n546;
  wire n547;
  wire n548;
  wire n549;
  wire n550;
  wire n551;
  wire n552;
  wire n553;
  wire n554;
  wire n555;
  wire n556;
  wire [15:0] n558;
  wire [15:0] n559;
  wire n561;
  wire n562;
  wire n564;
  wire n565;
  wire n566;
  wire n567;
  wire [7:0] n569;
  wire [7:0] n571;
  wire n573;
  wire n575;
  wire n576;
  wire [7:0] n577;
  wire [7:0] n578;
  wire n580;
  wire n582;
  wire n583;
  wire [1:0] n586;
  wire n588;
  wire [1:0] n590;
  wire n592;
  wire [1:0] n594;
  wire [1:0] n595;
  wire n596;
  wire [1:0] n598;
  wire [1:0] n601;
  wire n603;
  wire [15:0] n604;
  wire [15:0] n605;
  wire [6:0] n606;
  wire [6:0] n607;
  wire n608;
  wire n610;
  wire [7:0] n611;
  wire [1:0] n612;
  wire [1:0] n613;
  wire n614;
  wire n616;
  wire n618;
  wire [1:0] n620;
  wire n621;
  wire n623;
  wire n624;
  wire n625;
  wire n626;
  wire n627;
  wire [7:0] n628;
  wire [7:0] n629;
  wire n630;
  wire n631;
  wire n632;
  wire n634;
  wire n636;
  wire n638;
  wire n639;
  wire n641;
  wire n642;
  wire [7:0] n643;
  wire [7:0] n644;
  wire n646;
  wire [15:0] n647;
  wire [15:0] n648;
  wire n650;
  wire [15:0] n651;
  wire [15:0] n654;
  wire n656;
  wire n658;
  wire n660;
  wire [15:0] n663;
  wire [15:0] n664;
  wire n666;
  wire [7:0] n667;
  wire [7:0] n670;
  wire [15:0] n671;
  wire [15:0] n672;
  wire n674;
  wire n676;
  wire [7:0] n677;
  wire [7:0] n680;
  wire [15:0] n681;
  wire [15:0] n682;
  wire n684;
  wire [15:0] n686;
  wire [7:0] n687;
  wire n689;
  wire [7:0] n690;
  wire [7:0] n693;
  wire [15:0] n694;
  wire [15:0] n695;
  wire [15:0] n696;
  wire [15:0] n697;
  wire [15:0] n698;
  wire n700;
  wire n702;
  wire [3:0] n703;
  wire n705;
  wire n706;
  wire [1:0] n707;
  wire n709;
  wire n710;
  wire n712;
  wire n713;
  wire n714;
  wire n715;
  wire n716;
  wire n717;
  wire n718;
  wire n719;
  wire n721;
  wire [15:0] n722;
  wire [15:0] n723;
  wire [5:0] n724;
  wire [7:0] n725;
  wire [7:0] n726;
  wire [7:0] n727;
  wire [7:0] n728;
  wire [7:0] n729;
  wire [7:0] n730;
  reg [7:0] n731;
  wire [7:0] n732;
  wire [7:0] n733;
  wire [7:0] n734;
  wire [7:0] n735;
  wire [7:0] n736;
  wire [7:0] n737;
  reg [7:0] n738;
  reg [15:0] n739;
  wire [15:0] n740;
  wire [15:0] n741;
  wire [15:0] n742;
  wire [15:0] n743;
  wire [15:0] n744;
  wire [15:0] n745;
  wire [15:0] n747;
  wire [15:0] n749;
  wire [15:0] n750;
  wire [15:0] n751;
  wire [15:0] n752;
  wire [15:0] n753;
  wire [15:0] n754;
  wire [15:0] n755;
  wire [15:0] n756;
  wire [15:0] n757;
  wire [15:0] n758;
  wire [15:0] n759;
  wire [15:0] n760;
  wire [15:0] n761;
  wire n763;
  wire [15:0] n764;
  wire [7:0] n765;
  wire n766;
  wire n767;
  wire n769;
  wire n770;
  wire [7:0] n772;
  wire [2:0] n773;
  wire n774;
  wire n775;
  wire n776;
  wire n777;
  wire [2:0] n778;
  wire [2:0] n779;
  wire n780;
  wire n781;
  wire n782;
  wire n783;
  wire n784;
  wire n785;
  wire n786;
  wire n787;
  wire n788;
  wire n789;
  wire n790;
  wire n791;
  wire n792;
  wire n793;
  wire n794;
  wire n796;
  wire n797;
  wire n798;
  wire n799;
  wire n800;
  wire n801;
  wire n802;
  wire n803;
  wire n804;
  wire n805;
  wire n806;
  wire n807;
  wire [1:0] n808;
  wire [2:0] n809;
  wire n810;
  wire [1:0] n811;
  wire [1:0] n812;
  wire [2:0] n813;
  wire n814;
  wire n815;
  wire n816;
  wire n817;
  wire n819;
  wire n820;
  wire n821;
  wire n822;
  wire n823;
  wire n824;
  wire n826;
  wire n827;
  wire n828;
  wire n829;
  wire n830;
  wire n831;
  wire n833;
  wire n834;
  wire n835;
  wire n836;
  wire n837;
  wire n838;
  wire n839;
  wire n840;
  wire n841;
  wire n842;
  wire n843;
  wire n844;
  wire [1:0] n845;
  wire [2:0] n846;
  wire [1:0] n847;
  wire [2:0] n848;
  wire n849;
  wire n850;
  wire [15:0] n851;
  wire n852;
  wire [1:0] n853;
  wire n854;
  wire n855;
  wire [2:0] n856;
  wire [2:0] n857;
  wire [15:0] n858;
  wire [15:0] n859;
  wire n860;
  wire n861;
  wire n862;
  wire n863;
  wire n864;
  wire n865;
  wire [3:0] n867;
  wire n869;
  wire n871;
  wire n872;
  wire n873;
  wire n874;
  wire n876;
  wire n877;
  wire n878;
  wire n879;
  wire n880;
  wire n881;
  wire n882;
  wire n883;
  wire [8:0] n885;
  wire [7:0] n886;
  wire [8:0] n888;
  wire [8:0] n889;
  wire [8:0] n891;
  wire [7:0] n892;
  wire [8:0] n894;
  wire [8:0] n895;
  wire [8:0] n896;
  wire n897;
  wire n898;
  wire n899;
  wire [8:0] n901;
  wire [8:0] n903;
  wire [8:0] n904;
  wire n905;
  wire n906;
  wire n907;
  wire n908;
  wire n909;
  wire n910;
  wire n911;
  wire n912;
  wire n913;
  wire n914;
  wire n915;
  wire n916;
  wire n917;
  wire n918;
  wire n919;
  wire n920;
  wire [2:0] n921;
  wire n922;
  wire [2:0] n923;
  wire [2:0] n924;
  wire n925;
  wire n926;
  wire n927;
  wire n928;
  wire [7:0] n929;
  wire n932;
  wire n933;
  wire n935;
  wire n937;
  wire n938;
  wire [7:0] n939;
  wire [15:0] n940;
  wire [15:0] n941;
  wire [15:0] n942;
  wire [15:0] n943;
  wire [15:0] n945;
  wire [15:0] n946;
  wire [15:0] n947;
  wire [15:0] n948;
  wire [15:0] n950;
  wire [15:0] n953;
  wire n954;
  wire n955;
  wire n956;
  wire n957;
  wire n958;
  wire n959;
  wire n960;
  wire n961;
  wire n962;
  wire n963;
  wire n964;
  wire n965;
  wire [7:0] n968;
  wire n969;
  wire n970;
  wire n971;
  wire n972;
  wire n973;
  wire n974;
  wire n975;
  wire [7:0] n978;
  wire n979;
  wire [7:0] n980;
  wire n981;
  wire [7:0] n982;
  wire n983;
  wire n984;
  wire n985;
  wire n986;
  wire n987;
  wire n988;
  wire n989;
  wire n990;
  wire n991;
  wire n992;
  wire [3:0] n994;
  wire n995;
  wire [3:0] n996;
  wire [3:0] n997;
  wire [15:0] n998;
  wire [15:0] n999;
  wire [2:0] n1002;
  localparam [15:0] n1003 = 16'b0000000000000000;
  wire [9:0] n1004;
  wire [2:0] n1005;
  wire [15:0] n1006;
  wire [15:0] n1007;
  wire n1008;
  wire [3:0] n1009;
  wire [3:0] n1010;
  wire [1:0] n1011;
  wire [15:0] n1012;
  wire [15:0] n1013;
  wire n1014;
  wire n1018;
  wire n1020;
  wire n1021;
  wire [15:0] n1022;
  wire [15:0] n1023;
  wire [15:0] n1024;
  wire n1026;
  wire n1028;
  wire n1029;
  wire n1030;
  wire n1031;
  wire n1032;
  wire [15:0] n1035;
  wire [15:0] n1036;
  wire n1037;
  wire n1039;
  wire n1040;
  wire n1042;
  wire n1044;
  wire n1045;
  wire n1046;
  wire [2:0] n1047;
  wire n1049;
  wire n1050;
  wire [15:0] n1052;
  wire [15:0] n1054;
  wire [15:0] n1055;
  wire [15:0] n1056;
  wire n1057;
  wire n1059;
  wire n1060;
  wire [15:0] n1061;
  wire [15:0] n1062;
  wire [15:0] n1063;
  wire [15:0] n1064;
  wire [15:0] n1065;
  wire [7:0] n1066;
  wire n1067;
  wire [7:0] n1068;
  wire [7:0] n1069;
  wire [7:0] n1070;
  wire [7:0] n1071;
  wire n1072;
  wire n1073;
  wire [15:0] n1074;
  wire [7:0] n1075;
  wire [1:0] n1076;
  wire n1077;
  wire n1078;
  wire [7:0] n1079;
  wire [7:0] n1080;
  wire [7:0] n1081;
  wire [7:0] n1082;
  wire n1084;
  wire [15:0] n1085;
  wire [15:0] n1086;
  wire n1087;
  wire [7:0] n1088;
  wire [7:0] n1089;
  wire [7:0] n1090;
  wire [7:0] n1091;
  wire [7:0] n1092;
  wire [7:0] n1093;
  wire [1:0] n1094;
  wire n1095;
  wire n1096;
  wire n1097;
  wire n1098;
  wire [7:0] n1099;
  wire n1100;
  wire n1101;
  wire n1102;
  wire n1103;
  wire [3:0] n1105;
  wire n1108;
  wire n1114;
  wire [7:0] n1115;
  wire [7:0] n1116;
  wire n1117;
  wire [1:0] n1118;
  wire n1119;
  wire n1121;
  wire n1124;
  wire n1125;
  wire n1127;
  wire n1130;
  wire n1131;
  wire n1133;
  wire n1136;
  wire n1137;
  wire n1139;
  wire n1142;
  wire n1144;
  wire [2:0] n1145;
  reg [7:0] n1146;
  wire n1147;
  reg n1148;
  wire n1149;
  reg n1150;
  wire n1151;
  reg n1152;
  wire n1153;
  reg n1154;
  wire n1155;
  reg n1156;
  wire n1157;
  reg n1158;
  wire n1159;
  reg n1160;
  reg [7:0] n1161;
  wire n1162;
  wire [7:0] n1163;
  reg [7:0] n1164;
  wire [7:0] n1165;
  wire [6:0] n1166;
  wire [6:0] n1167;
  wire [6:0] n1168;
  wire [7:0] n1169;
  wire n1170;
  wire [7:0] n1171;
  wire [7:0] n1172;
  wire n1173;
  wire n1175;
  wire n1176;
  wire n1177;
  wire n1178;
  wire [7:0] n1179;
  wire [7:0] n1180;
  wire [15:0] n1181;
  wire [15:0] n1182;
  wire [15:0] n1183;
  wire n1184;
  wire n1185;
  wire n1187;
  wire n1188;
  wire [6:0] n1189;
  wire n1190;
  wire n1191;
  wire n1192;
  wire [7:0] n1193;
  wire [7:0] n1194;
  wire [7:0] n1195;
  wire n1196;
  wire n1199;
  wire n1200;
  wire n1202;
  wire n1205;
  wire n1206;
  wire n1207;
  wire n1208;
  wire n1209;
  wire n1210;
  wire n1211;
  wire n1212;
  wire n1213;
  wire n1214;
  wire n1215;
  wire n1216;
  wire n1217;
  wire n1218;
  wire n1219;
  wire n1220;
  wire n1221;
  wire n1222;
  wire [6:0] n1223;
  wire [6:0] n1224;
  wire [6:0] n1225;
  wire n1226;
  wire n1228;
  wire n1229;
  wire n1230;
  wire n1231;
  wire n1232;
  wire [7:0] n1233;
  wire [3:0] n1234;
  wire [3:0] n1235;
  wire [7:0] n1236;
  wire [7:0] n1237;
  wire [3:0] n1238;
  wire [3:0] n1239;
  wire [7:0] n1240;
  wire [7:0] n1241;
  wire [7:0] n1242;
  wire n1243;
  wire [4:0] n1246;
  wire [4:0] n1247;
  wire [4:0] n1248;
  wire [4:0] n1250;
  wire n1253;
  wire n1254;
  wire n1255;
  wire n1256;
  wire [2:0] n1259;
  wire n1260;
  wire n1261;
  wire [2:0] n1262;
  wire [2:0] n1263;
  wire [1:0] n1265;
  wire n1266;
  wire n1268;
  wire n1269;
  wire n1270;
  wire [7:0] n1272;
  wire [7:0] n1273;
  wire n1274;
  wire n1275;
  wire n1276;
  wire n1277;
  wire n1278;
  wire n1279;
  wire n1281;
  wire n1283;
  wire n1284;
  wire n1286;
  wire n1287;
  wire n1288;
  wire n1289;
  wire n1290;
  wire n1292;
  wire n1293;
  wire n1294;
  wire n1296;
  wire n1298;
  wire n1300;
  wire n1302;
  wire n1304;
  wire [4:0] n1305;
  reg [7:0] n1306;
  reg [7:0] n1307;
  wire [7:0] n1308;
  reg [7:0] n1309;
  wire [7:0] n1310;
  reg [7:0] n1311;
  wire [7:0] n1312;
  reg [7:0] n1313;
  wire [7:0] n1314;
  wire [7:0] n1315;
  wire [7:0] n1316;
  wire [7:0] n1317;
  wire [7:0] n1318;
  wire [15:0] n1319;
  wire [15:0] n1320;
  wire n1322;
  wire n1323;
  wire n1324;
  wire n1325;
  wire n1326;
  wire n1327;
  wire n1328;
  wire n1331;
  wire n1332;
  wire n1333;
  wire n1334;
  wire n1335;
  wire n1336;
  wire [7:0] n1337;
  wire [15:0] n1338;
  wire [7:0] n1339;
  wire [7:0] n1340;
  wire [7:0] n1341;
  wire [7:0] n1342;
  wire [7:0] n1343;
  wire n1344;
  wire [7:0] n1345;
  wire [15:0] n1346;
  wire [15:0] n1347;
  wire n1348;
  wire [15:0] n1349;
  wire [7:0] n1350;
  wire [1:0] n1351;
  wire n1352;
  wire n1353;
  wire n1354;
  wire n1355;
  wire n1356;
  wire [7:0] n1357;
  wire n1358;
  wire n1359;
  wire n1360;
  wire n1361;
  wire n1362;
  wire [4:0] n1363;
  wire n1364;
  wire n1365;
  wire [3:0] n1366;
  wire n1367;
  wire n1368;
  wire [2:0] n1369;
  wire n1370;
  wire [15:0] n1376;
  wire [7:0] n1377;
  wire [7:0] n1378;
  wire [7:0] n1379;
  wire [7:0] n1380;
  wire [7:0] n1381;
  wire [7:0] n1382;
  wire [7:0] n1383;
  wire [15:0] n1384;
  wire [15:0] n1385;
  wire n1386;
  wire [15:0] n1387;
  wire [7:0] n1388;
  wire [1:0] n1389;
  wire [1:0] n1390;
  wire [1:0] n1391;
  wire n1392;
  wire n1393;
  wire n1394;
  wire [7:0] n1395;
  wire n1396;
  wire n1397;
  wire n1398;
  wire n1399;
  wire [7:0] n1400;
  wire [4:0] n1401;
  wire n1402;
  wire n1403;
  wire [3:0] n1404;
  wire n1405;
  wire n1406;
  wire [2:0] n1407;
  wire n1408;
  wire [2:0] n1492;
  wire [2:0] n1493;
  wire n1497;
  wire n1498;
  wire [1:0] n1502;
  wire [1:0] n1503;
  wire [3:0] n1530;
  wire [19:0] n1531;
  wire [19:0] n1532;
  wire [19:0] n1533;
  wire [15:0] n1534;
  wire [19:0] n1536;
  wire [19:0] n1537;
  wire [11:0] n1538;
  wire n1543;
  wire [7:0] n1544;
  wire [7:0] n1545;
  wire [7:0] n1546;
  wire [31:0] n1548;
  wire [31:0] n1549;
  wire [31:0] n1550;
  wire [15:0] n1551;
  wire [15:0] n1552;
  wire [31:0] n1553;
  wire n1556;
  wire [1:0] n1563;
  wire [2:0] n1564;
  wire n1565;
  wire n1567;
  wire n1568;
  wire [1:0] n1569;
  wire n1571;
  wire n1572;
  wire n1573;
  wire [2:0] n1575;
  wire [2:0] n1576;
  wire [1:0] n1577;
  wire [2:0] n1578;
  wire n1579;
  wire n1581;
  wire n1582;
  wire [1:0] n1583;
  wire n1585;
  wire n1586;
  wire n1587;
  wire [2:0] n1589;
  wire [2:0] n1590;
  wire [1:0] n1591;
  wire [2:0] n1592;
  wire n1593;
  wire [2:0] n1595;
  wire [2:0] n1596;
  wire n1597;
  wire n1599;
  wire n1600;
  wire n1602;
  wire n1603;
  wire n1604;
  wire [2:0] n1606;
  wire [2:0] n1607;
  wire n1608;
  wire n1610;
  wire n1611;
  wire n1612;
  wire n1614;
  wire n1616;
  wire n1618;
  wire n1619;
  wire n1620;
  wire [2:0] n1621;
  wire n1623;
  wire n1624;
  wire n1626;
  wire n1629;
  wire n1630;
  wire [1:0] n1642;
  wire [2:0] n1643;
  wire n1645;
  wire n1647;
  wire n1649;
  wire n1650;
  wire n1651;
  wire n1652;
  wire n1653;
  wire n1655;
  wire n1656;
  wire [2:0] n1657;
  wire n1658;
  wire [2:0] n1660;
  wire n1662;
  wire n1664;
  wire n1666;
  wire n1667;
  wire n1668;
  wire n1669;
  wire n1670;
  wire [1:0] n1671;
  wire n1673;
  wire n1674;
  wire [2:0] n1675;
  wire [2:0] n1677;
  wire n1679;
  wire n1680;
  wire [2:0] n1681;
  wire [2:0] n1683;
  wire n1684;
  wire n1686;
  wire n1687;
  wire [2:0] n1688;
  wire [2:0] n1690;
  wire n1692;
  wire n1693;
  wire n1695;
  wire n1696;
  wire [2:0] n1697;
  wire n1698;
  wire [2:0] n1700;
  wire n1702;
  wire n1703;
  wire [2:0] n1704;
  wire n1707;
  wire n1708;
  wire [2:0] n1709;
  wire [2:0] n1711;
  wire n1713;
  wire n1714;
  wire [2:0] n1715;
  wire [15:0] n1717;
  wire n1718;
  wire [15:0] n1719;
  wire [15:0] n1721;
  wire n1725;
  wire n1726;
  wire n1727;
  wire n1728;
  wire n1729;
  wire n1731;
  wire n1732;
  wire n1733;
  wire n1734;
  wire n1735;
  wire n1736;
  wire n1738;
  wire n1740;
  wire n1741;
  wire n1743;
  wire n1744;
  wire n1746;
  wire n1747;
  wire n1749;
  wire n1750;
  wire n1752;
  wire n1753;
  reg n1755;
  reg n1757;
  wire n1759;
  wire n1762;
  wire n1765;
  wire n1766;
  wire n1767;
  wire n1769;
  wire n1771;
  wire n1773;
  wire n1775;
  wire n1776;
  wire n1777;
  wire n1779;
  wire n1781;
  wire n1783;
  wire n1784;
  wire n1785;
  wire n1787;
  wire n1788;
  wire n1790;
  wire n1792;
  wire n1793;
  wire n1795;
  wire n1796;
  wire n1798;
  wire n1799;
  wire n1801;
  wire n1803;
  wire n1804;
  wire n1805;
  wire n1806;
  wire [1:0] n1807;
  wire n1809;
  wire n1811;
  wire n1812;
  wire n1814;
  wire n1815;
  reg n1817;
  reg n1819;
  wire n1820;
  wire n1821;
  wire [15:0] n1823;
  wire [15:0] n1824;
  wire [7:0] n1827;
  wire [7:0] n1828;
  wire [7:0] n1829;
  wire [7:0] n1830;
  wire [7:0] n1831;
  wire [7:0] n1832;
  wire [7:0] n1833;
  wire [7:0] n1834;
  wire n1836;
  wire n1837;
  wire n1839;
  wire n1840;
  wire [7:0] n1841;
  wire [7:0] n1842;
  wire [7:0] n1843;
  wire [7:0] n1844;
  wire n1846;
  wire n1847;
  wire [7:0] n1848;
  wire [7:0] n1849;
  wire [7:0] n1850;
  wire [7:0] n1851;
  wire n1853;
  wire n1854;
  wire [7:0] n1855;
  wire [7:0] n1856;
  wire [7:0] n1857;
  wire [7:0] n1858;
  wire n1860;
  wire n1861;
  wire [7:0] n1862;
  wire [7:0] n1863;
  wire [7:0] n1864;
  wire [7:0] n1865;
  wire n1866;
  wire n1868;
  wire n1870;
  wire n1871;
  wire n1873;
  wire n1875;
  wire n1876;
  wire n1877;
  wire n1878;
  wire [7:0] n1879;
  wire [7:0] n1880;
  wire [7:0] n1881;
  wire [7:0] n1882;
  wire [7:0] regs_n1884;
  wire [7:0] regs_n1885;
  wire [7:0] regs_n1886;
  wire [7:0] regs_n1887;
  wire [7:0] regs_n1888;
  wire [7:0] regs_n1889;
  wire [127:0] regs_n1890;
  wire [127:0] n1891;
  wire n1910;
  wire n1911;
  wire [7:0] n1912;
  wire [7:0] n1913;
  wire [7:0] n1914;
  wire n1916;
  wire n1918;
  wire n1919;
  wire n1921;
  wire n1922;
  wire n1924;
  wire n1925;
  wire n1927;
  wire n1928;
  wire n1930;
  wire n1931;
  wire n1933;
  wire [7:0] n1934;
  wire n1936;
  wire [7:0] n1937;
  wire n1939;
  wire n1941;
  wire n1943;
  wire [7:0] n1944;
  wire n1946;
  wire [7:0] n1947;
  wire n1949;
  wire n1951;
  wire n1952;
  wire [7:0] n1955;
  wire n1957;
  wire [9:0] n1958;
  reg [7:0] n1961;
  wire n1963;
  wire n1964;
  wire [7:0] n1965;
  wire [7:0] n1966;
  wire [7:0] n1967;
  wire n1969;
  wire n1971;
  wire n1972;
  wire n1974;
  wire n1975;
  wire n1977;
  wire n1978;
  wire n1980;
  wire n1981;
  wire n1983;
  wire n1984;
  wire n1986;
  wire [7:0] n1987;
  wire n1989;
  wire [7:0] n1990;
  wire n1992;
  wire n1994;
  wire [5:0] n1995;
  reg [7:0] n1998;
  wire [7:0] n1999;
  wire [7:0] n2000;
  wire n2008;
  wire n2010;
  wire n2011;
  wire n2013;
  wire n2015;
  wire n2016;
  wire n2018;
  wire n2019;
  wire n2020;
  wire n2023;
  wire n2029;
  wire n2030;
  wire n2031;
  wire n2032;
  reg n2033_oldnmi_n;
  wire n2036;
  wire n2038;
  wire n2039;
  wire n2040;
  wire n2041;
  wire n2043;
  wire n2044;
  wire n2045;
  wire n2047;
  wire n2049;
  wire n2050;
  wire n2051;
  wire n2052;
  wire n2053;
  wire n2054;
  wire n2055;
  wire n2056;
  wire n2057;
  wire n2058;
  wire n2059;
  wire n2060;
  wire n2061;
  wire n2062;
  wire n2063;
  wire n2064;
  wire n2065;
  wire n2066;
  wire n2067;
  wire n2068;
  wire n2069;
  wire n2070;
  wire n2072;
  wire n2074;
  wire n2076;
  wire n2077;
  wire n2078;
  wire n2079;
  wire n2081;
  wire n2083;
  wire n2085;
  wire n2086;
  wire n2087;
  wire n2088;
  wire n2090;
  wire n2092;
  wire n2094;
  wire n2095;
  wire n2096;
  wire n2098;
  wire n2099;
  wire n2101;
  wire n2102;
  wire n2103;
  wire n2105;
  wire n2107;
  wire n2109;
  wire n2111;
  wire [2:0] n2113;
  wire n2115;
  wire n2119;
  wire [2:0] n2121;
  wire n2122;
  wire n2123;
  wire n2125;
  wire n2126;
  wire n2127;
  wire n2128;
  wire n2130;
  wire n2131;
  wire n2132;
  wire n2133;
  wire n2135;
  wire n2136;
  wire n2137;
  wire n2138;
  wire n2142;
  wire n2144;
  wire n2147;
  wire n2149;
  wire n2150;
  wire n2152;
  wire n2154;
  wire n2158;
  wire [2:0] n2161;
  wire n2163;
  wire [2:0] n2165;
  wire n2166;
  wire n2167;
  wire n2168;
  wire n2169;
  wire n2170;
  wire n2171;
  wire [2:0] n2172;
  wire n2173;
  wire n2174;
  wire n2175;
  wire n2176;
  wire n2177;
  wire n2178;
  wire [2:0] n2180;
  wire n2181;
  wire n2182;
  wire n2183;
  wire [2:0] n2184;
  wire n2185;
  wire n2186;
  wire n2187;
  wire [2:0] n2189;
  wire [2:0] n2190;
  wire n2191;
  wire n2192;
  wire n2195;
  wire n2196;
  wire [2:0] n2197;
  wire n2198;
  wire n2199;
  wire n2200;
  wire n2201;
  wire n2203;
  wire n2204;
  wire n2205;
  wire n2206;
  wire n2207;
  wire [2:0] n2209;
  wire [2:0] n2210;
  wire n2211;
  wire [2:0] n2212;
  wire [2:0] n2213;
  wire n2214;
  wire n2215;
  wire n2216;
  wire n2218;
  wire n2219;
  wire [2:0] n2220;
  wire n2221;
  wire n2222;
  wire n2223;
  wire [2:0] n2224;
  wire [2:0] n2225;
  wire n2226;
  wire n2227;
  wire n2228;
  wire n2230;
  wire n2232;
  wire [2:0] n2233;
  wire n2234;
  wire n2235;
  wire n2236;
  wire [2:0] n2237;
  wire [2:0] n2238;
  wire n2239;
  wire n2240;
  wire n2241;
  wire n2242;
  wire n2243;
  wire [2:0] n2244;
  wire n2245;
  wire n2246;
  wire n2248;
  wire n2250;
  wire n2251;
  wire [2:0] n2252;
  wire [2:0] n2253;
  wire n2254;
  wire n2255;
  wire n2256;
  wire n2257;
  wire n2258;
  wire n2259;
  wire [2:0] n2260;
  wire n2261;
  wire n2262;
  wire n2263;
  wire n2264;
  wire n2265;
  wire n2266;
  wire [2:0] n2267;
  wire [2:0] n2268;
  wire n2269;
  wire n2270;
  wire n2271;
  wire n2272;
  wire n2273;
  wire n2274;
  wire [2:0] n2275;
  wire n2276;
  wire n2277;
  wire n2278;
  wire n2279;
  wire n2280;
  wire n2281;
  wire n2330;
  wire n2331;
  wire n2332;
  wire [15:0] n2334;
  wire [15:0] n2335;
  wire [15:0] n2336;
  wire [31:0] n2337;
  wire [7:0] n2338;
  reg n2339;
  wire n2340;
  reg n2341;
  reg [15:0] n2342;
  reg [7:0] n2343;
  reg [7:0] n2344;
  reg [7:0] n2345;
  reg [7:0] n2346;
  reg [7:0] n2347;
  reg [7:0] n2348;
  reg [7:0] n2349;
  reg [15:0] n2350;
  reg [15:0] n2351;
  wire [2:0] n2352;
  reg [2:0] n2353;
  wire [2:0] n2354;
  reg [2:0] n2355;
  wire [2:0] n2356;
  reg [2:0] n2357;
  reg n2358;
  reg [15:0] n2359;
  reg [7:0] n2360;
  reg [1:0] n2361;
  wire [15:0] n2362;
  reg [15:0] n2363;
  wire [31:0] n2364;
  reg [31:0] n2365;
  wire [15:0] n2366;
  reg [15:0] n2367;
  reg [2:0] n2368;
  reg [2:0] n2369;
  reg n2370;
  reg n2371;
  reg n2372;
  wire n2373;
  wire n2374;
  reg n2375;
  wire n2376;
  wire n2377;
  reg n2378;
  reg n2379;
  reg [1:0] n2380;
  reg [1:0] n2381;
  reg [2:0] n2382;
  reg n2383;
  reg n2384;
  reg n2385;
  reg n2386;
  reg n2387;
  reg n2388;
  wire n2389;
  reg n2390;
  wire n2391;
  wire [7:0] n2392;
  reg [7:0] n2393;
  reg n2394;
  reg n2395;
  reg [7:0] n2396;
  wire [7:0] n2397;
  reg [7:0] n2398;
  wire [7:0] n2399;
  reg [7:0] n2400;
  reg [4:0] n2401;
  reg n2402;
  reg n2403;
  reg [3:0] n2404;
  reg n2405;
  reg n2406;
  reg [2:0] n2407;
  reg n2408;
  reg n2409;
  reg n2410;
  wire n2411;
  wire n2412;
  reg n2413;
  assign m1_n = n2339; //(module output)
  assign iorq = iorq_i; //(module output)
  assign noread = mcode_n291; //(module output)
  assign write = mcode_n292; //(module output)
  assign rfsh_n = n2341; //(module output)
  assign halt_n = n2029; //(module output)
  assign busak_n = n2031; //(module output)
  assign a = n2342; //(module output)
  assign \do  = n2343; //(module output)
  assign mc = mcycle; //(module output)
  assign ts = tstate; //(module output)
  assign intcycle_n = n2032; //(module output)
  assign inte = inte_ff1; //(module output)
  assign stop = i_djnz; //(module output)
  assign \reg  = n221; //(module output)
  /*# upstream/rtl/T80/T80.vhd:134:16 */
  assign acc = n2344; // (signal)
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign f = n2345; // (signal)
  /*# upstream/rtl/T80/T80.vhd:135:16 */
  assign ap = n2346; // (signal)
  /*# upstream/rtl/T80/T80.vhd:135:20 */
  assign fp = n2347; // (signal)
  /*# upstream/rtl/T80/T80.vhd:136:16 */
  assign i = n2348; // (signal)
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign r = n2349; // (signal)
  /*# upstream/rtl/T80/T80.vhd:138:16 */
  assign sp = n2350; // (signal)
  /*# upstream/rtl/T80/T80.vhd:138:20 */
  assign pc = n2351; // (signal)
  /*# upstream/rtl/T80/T80.vhd:140:16 */
  assign regdih = n1881; // (signal)
  /*# upstream/rtl/T80/T80.vhd:141:16 */
  assign regdil = n1882; // (signal)
  /*# upstream/rtl/T80/T80.vhd:142:16 */
  assign regbusa = n2334; // (signal)
  /*# upstream/rtl/T80/T80.vhd:143:16 */
  assign regbusb = n2335; // (signal)
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign regbusc = n2336; // (signal)
  /*# upstream/rtl/T80/T80.vhd:145:16 */
  assign regaddra_r = n2353; // (signal)
  /*# upstream/rtl/T80/T80.vhd:146:16 */
  assign regaddra = n1657; // (signal)
  /*# upstream/rtl/T80/T80.vhd:147:16 */
  assign regaddrb_r = n2355; // (signal)
  /*# upstream/rtl/T80/T80.vhd:148:16 */
  assign regaddrb = n1715; // (signal)
  /*# upstream/rtl/T80/T80.vhd:149:16 */
  assign regaddrc = n2357; // (signal)
  /*# upstream/rtl/T80/T80.vhd:150:16 */
  assign regweh = n1820; // (signal)
  /*# upstream/rtl/T80/T80.vhd:151:16 */
  assign regwel = n1821; // (signal)
  /*# upstream/rtl/T80/T80.vhd:152:16 */
  assign alternate = n2358; // (signal)
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign wz = n2359; // (signal)
  /*# upstream/rtl/T80/T80.vhd:156:16 */
  assign tmpaddr2 = n1824; // (signal)
  /*# upstream/rtl/T80/T80.vhd:157:16 */
  assign ir = n2360; // (signal)
  /*# upstream/rtl/T80/T80.vhd:158:16 */
  assign iset = n2361; // (signal)
  /*# upstream/rtl/T80/T80.vhd:159:16 */
  assign regbusa_r = n2363; // (signal)
  /*# upstream/rtl/T80/T80.vhd:160:16 */
  assign mulu_prod32 = n2365; // (signal)
  /*# upstream/rtl/T80/T80.vhd:161:16 */
  assign mulu_tmp = n2337; // (signal)
  /*# upstream/rtl/T80/T80.vhd:162:16 */
  assign mulu_fakt1 = n2367; // (signal)
  /*# upstream/rtl/T80/T80.vhd:164:16 */
  assign id16 = n1719; // (signal)
  /*# upstream/rtl/T80/T80.vhd:165:16 */
  assign save_mux = n440; // (signal)
  /*# upstream/rtl/T80/T80.vhd:167:16 */
  assign tstate = n2368; // (signal)
  /*# upstream/rtl/T80/T80.vhd:168:16 */
  assign mcycle = n2369; // (signal)
  /*# upstream/rtl/T80/T80.vhd:169:16 */
  assign inte_ff1 = n2370; // (signal)
  /*# upstream/rtl/T80/T80.vhd:170:16 */
  assign inte_ff2 = n2371; // (signal)
  /*# upstream/rtl/T80/T80.vhd:171:16 */
  assign halt_ff = n2372; // (signal)
  /*# upstream/rtl/T80/T80.vhd:172:16 */
  always @*
    busreq_s = n2375; // (isignal)
  initial
    busreq_s = 1'b0;
  /*# upstream/rtl/T80/T80.vhd:173:16 */
  always @*
    busack = n2378; // (isignal)
  initial
    busack = 1'b0;
  /*# upstream/rtl/T80/T80.vhd:174:16 */
  assign clken = n413; // (signal)
  /*# upstream/rtl/T80/T80.vhd:175:16 */
  assign nmi_s = n2379; // (signal)
  /*# upstream/rtl/T80/T80.vhd:176:16 */
  assign istatus = n2380; // (signal)
  /*# upstream/rtl/T80/T80.vhd:178:16 */
  assign di_reg = di; // (signal)
  /*# upstream/rtl/T80/T80.vhd:179:16 */
  assign t_res = n416; // (signal)
  /*# upstream/rtl/T80/T80.vhd:180:16 */
  assign xy_state = n2381; // (signal)
  /*# upstream/rtl/T80/T80.vhd:181:16 */
  assign pre_xy_f_m = n2382; // (signal)
  /*# upstream/rtl/T80/T80.vhd:182:16 */
  assign nextis_xy_fetch = n438; // (signal)
  /*# upstream/rtl/T80/T80.vhd:183:16 */
  assign xy_ind = n2383; // (signal)
  /*# upstream/rtl/T80/T80.vhd:184:16 */
  assign no_btr = n2384; // (signal)
  /*# upstream/rtl/T80/T80.vhd:185:16 */
  assign btr_r = n2385; // (signal)
  /*# upstream/rtl/T80/T80.vhd:186:16 */
  assign btr_r2 = n2386; // (signal)
  /*# upstream/rtl/T80/T80.vhd:187:16 */
  assign auto_wait = n2332; // (signal)
  /*# upstream/rtl/T80/T80.vhd:188:16 */
  assign auto_wait_t1 = n2387; // (signal)
  /*# upstream/rtl/T80/T80.vhd:189:16 */
  assign auto_wait_t2 = n2388; // (signal)
  /*# upstream/rtl/T80/T80.vhd:190:16 */
  assign incdecz = n2390; // (signal)
  /*# upstream/rtl/T80/T80.vhd:191:16 */
  assign last_b = n2393; // (signal)
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign q_reg = n2338; // (signal)
  /*# upstream/rtl/T80/T80.vhd:196:16 */
  assign f_last = n2396; // (signal)
  /*# upstream/rtl/T80/T80.vhd:199:16 */
  assign busb = n2398; // (signal)
  /*# upstream/rtl/T80/T80.vhd:200:16 */
  assign busa = n2400; // (signal)
  /*# upstream/rtl/T80/T80.vhd:201:16 */
  assign alu_q = alu_n406; // (signal)
  /*# upstream/rtl/T80/T80.vhd:202:16 */
  assign f_out = alu_n407; // (signal)
  /*# upstream/rtl/T80/T80.vhd:205:16 */
  assign read_to_reg_r = n2401; // (signal)
  /*# upstream/rtl/T80/T80.vhd:206:16 */
  assign arith16_r = n2402; // (signal)
  /*# upstream/rtl/T80/T80.vhd:207:16 */
  assign z16_r = n2403; // (signal)
  /*# upstream/rtl/T80/T80.vhd:208:16 */
  assign alu_op_r = n2404; // (signal)
  /*# upstream/rtl/T80/T80.vhd:209:16 */
  assign save_alu_r = n2405; // (signal)
  /*# upstream/rtl/T80/T80.vhd:210:16 */
  assign preservec_r = n2406; // (signal)
  /*# upstream/rtl/T80/T80.vhd:211:16 */
  assign mcycles = n2407; // (signal)
  /*# upstream/rtl/T80/T80.vhd:214:16 */
  assign mcycles_d = mcode_n240; // (signal)
  /*# upstream/rtl/T80/T80.vhd:215:16 */
  assign tstates = mcode_n241; // (signal)
  /*# upstream/rtl/T80/T80.vhd:216:16 */
  assign intcycle = n2408; // (signal)
  /*# upstream/rtl/T80/T80.vhd:217:16 */
  assign nmicycle = n2409; // (signal)
  /*# upstream/rtl/T80/T80.vhd:218:16 */
  assign inc_pc = mcode_n243; // (signal)
  /*# upstream/rtl/T80/T80.vhd:219:16 */
  assign inc_wz = mcode_n244; // (signal)
  /*# upstream/rtl/T80/T80.vhd:220:16 */
  assign incdec_16 = mcode_n245; // (signal)
  /*# upstream/rtl/T80/T80.vhd:221:16 */
  assign prefix = mcode_n242; // (signal)
  /*# upstream/rtl/T80/T80.vhd:222:16 */
  assign read_to_acc = mcode_n247; // (signal)
  /*# upstream/rtl/T80/T80.vhd:223:16 */
  assign read_to_reg = mcode_n246; // (signal)
  /*# upstream/rtl/T80/T80.vhd:224:16 */
  assign set_busb_to = mcode_n249; // (signal)
  /*# upstream/rtl/T80/T80.vhd:225:16 */
  assign set_busa_to = mcode_n248; // (signal)
  /*# upstream/rtl/T80/T80.vhd:226:16 */
  assign alu_op = mcode_n250; // (signal)
  /*# upstream/rtl/T80/T80.vhd:227:16 */
  assign save_alu = mcode_n251; // (signal)
  /*# upstream/rtl/T80/T80.vhd:228:16 */
  assign rot_akku = mcode_n252; // (signal)
  /*# upstream/rtl/T80/T80.vhd:229:16 */
  assign preservec = mcode_n253; // (signal)
  /*# upstream/rtl/T80/T80.vhd:230:16 */
  assign arith16 = mcode_n254; // (signal)
  /*# upstream/rtl/T80/T80.vhd:231:16 */
  assign set_addr_to = mcode_n255; // (signal)
  /*# upstream/rtl/T80/T80.vhd:232:16 */
  assign jump = mcode_n257; // (signal)
  /*# upstream/rtl/T80/T80.vhd:233:16 */
  assign jumpe = mcode_n258; // (signal)
  /*# upstream/rtl/T80/T80.vhd:234:16 */
  assign jumpxy = mcode_n259; // (signal)
  /*# upstream/rtl/T80/T80.vhd:235:16 */
  assign call = mcode_n260; // (signal)
  /*# upstream/rtl/T80/T80.vhd:236:16 */
  assign rstp = mcode_n261; // (signal)
  /*# upstream/rtl/T80/T80.vhd:237:16 */
  assign ldz = mcode_n262; // (signal)
  /*# upstream/rtl/T80/T80.vhd:238:16 */
  assign ldw = mcode_n263; // (signal)
  /*# upstream/rtl/T80/T80.vhd:239:16 */
  assign ldsphl = mcode_n264; // (signal)
  /*# upstream/rtl/T80/T80.vhd:240:16 */
  assign ldhlsp = mcode_n265; // (signal)
  /*# upstream/rtl/T80/T80.vhd:241:16 */
  assign addspdd = mcode_n266; // (signal)
  /*# upstream/rtl/T80/T80.vhd:242:16 */
  assign iorq_i = mcode_n256; // (signal)
  /*# upstream/rtl/T80/T80.vhd:243:16 */
  assign special_ld = mcode_n267; // (signal)
  /*# upstream/rtl/T80/T80.vhd:244:16 */
  assign exchangedh = mcode_n268; // (signal)
  /*# upstream/rtl/T80/T80.vhd:245:16 */
  assign exchangerp = mcode_n269; // (signal)
  /*# upstream/rtl/T80/T80.vhd:246:16 */
  assign exchangeaf = mcode_n270; // (signal)
  /*# upstream/rtl/T80/T80.vhd:247:16 */
  assign exchangers = mcode_n271; // (signal)
  /*# upstream/rtl/T80/T80.vhd:248:16 */
  assign exchangewh = mcode_n272; // (signal)
  /*# upstream/rtl/T80/T80.vhd:249:16 */
  assign i_djnz = mcode_n273; // (signal)
  /*# upstream/rtl/T80/T80.vhd:250:16 */
  assign i_cpl = mcode_n274; // (signal)
  /*# upstream/rtl/T80/T80.vhd:251:16 */
  assign i_ccf = mcode_n275; // (signal)
  /*# upstream/rtl/T80/T80.vhd:252:16 */
  assign i_scf = mcode_n276; // (signal)
  /*# upstream/rtl/T80/T80.vhd:253:16 */
  assign i_retn = mcode_n277; // (signal)
  /*# upstream/rtl/T80/T80.vhd:254:16 */
  assign i_bt = mcode_n278; // (signal)
  /*# upstream/rtl/T80/T80.vhd:255:16 */
  assign i_bc = mcode_n279; // (signal)
  /*# upstream/rtl/T80/T80.vhd:256:16 */
  assign i_btr = mcode_n280; // (signal)
  /*# upstream/rtl/T80/T80.vhd:257:16 */
  assign i_rld = mcode_n281; // (signal)
  /*# upstream/rtl/T80/T80.vhd:258:16 */
  assign i_rrd = mcode_n282; // (signal)
  /*# upstream/rtl/T80/T80.vhd:259:16 */
  assign i_rxdd = n2410; // (signal)
  /*# upstream/rtl/T80/T80.vhd:260:16 */
  assign i_inrc = mcode_n283; // (signal)
  /*# upstream/rtl/T80/T80.vhd:261:16 */
  assign i_mulub = mcode_n284; // (signal)
  /*# upstream/rtl/T80/T80.vhd:262:16 */
  assign i_mulu = mcode_n285; // (signal)
  /*# upstream/rtl/T80/T80.vhd:263:16 */
  assign setwz = mcode_n286; // (signal)
  /*# upstream/rtl/T80/T80.vhd:264:16 */
  assign setdi = mcode_n287; // (signal)
  /*# upstream/rtl/T80/T80.vhd:265:16 */
  assign setei = mcode_n288; // (signal)
  /*# upstream/rtl/T80/T80.vhd:266:16 */
  assign imode = mcode_n289; // (signal)
  /*# upstream/rtl/T80/T80.vhd:267:16 */
  assign halt = mcode_n290; // (signal)
  /*# upstream/rtl/T80/T80.vhd:268:16 */
  assign xybit_undoc = mcode_n294; // (signal)
  /*# upstream/rtl/T80/T80.vhd:269:16 */
  assign no_pc = mcode_n293; // (signal)
  /*# upstream/rtl/T80/T80.vhd:270:16 */
  assign dor = regs_n1890; // (signal)
  /*# upstream/rtl/T80/T80.vhd:274:25 */
  assign n209 = {inte_ff2, inte_ff1};
  /*# upstream/rtl/T80/T80.vhd:274:36 */
  assign n210 = {n209, istatus};
  /*# upstream/rtl/T80/T80.vhd:274:46 */
  assign n211 = {n210, dor};
  /*# upstream/rtl/T80/T80.vhd:274:52 */
  assign n212 = {n211, pc};
  /*# upstream/rtl/T80/T80.vhd:274:75 */
  assign n213 = {n212, sp};
  /*# upstream/rtl/T80/T80.vhd:274:98 */
  assign n214 = {n213, r};
  /*# upstream/rtl/T80/T80.vhd:274:120 */
  assign n215 = {n214, i};
  /*# upstream/rtl/T80/T80.vhd:274:124 */
  assign n216 = {n215, fp};
  /*# upstream/rtl/T80/T80.vhd:274:129 */
  assign n217 = {n216, ap};
  /*# upstream/rtl/T80/T80.vhd:274:134 */
  assign n218 = {n217, f};
  /*# upstream/rtl/T80/T80.vhd:274:138 */
  assign n219 = {n218, acc};
  /*# upstream/rtl/T80/T80.vhd:274:159 */
  assign n220 = ~alternate;
  /*# upstream/rtl/T80/T80.vhd:274:144 */
  assign n221 = n220 ? n219 : n239;
  /*# upstream/rtl/T80/T80.vhd:275:40 */
  assign n222 = {inte_ff2, inte_ff1};
  /*# upstream/rtl/T80/T80.vhd:275:51 */
  assign n223 = {n222, istatus};
  /*# upstream/rtl/T80/T80.vhd:275:66 */
  assign n224 = dor[127:112]; // extract
  /*# upstream/rtl/T80/T80.vhd:275:61 */
  assign n225 = {n223, n224};
  /*# upstream/rtl/T80/T80.vhd:275:88 */
  assign n226 = dor[47:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:275:83 */
  assign n227 = {n225, n226};
  /*# upstream/rtl/T80/T80.vhd:275:107 */
  assign n228 = dor[63:48]; // extract
  /*# upstream/rtl/T80/T80.vhd:275:102 */
  assign n229 = {n227, n228};
  /*# upstream/rtl/T80/T80.vhd:275:127 */
  assign n230 = dor[111:64]; // extract
  /*# upstream/rtl/T80/T80.vhd:275:122 */
  assign n231 = {n229, n230};
  /*# upstream/rtl/T80/T80.vhd:275:143 */
  assign n232 = {n231, pc};
  /*# upstream/rtl/T80/T80.vhd:276:70 */
  assign n233 = {n232, sp};
  /*# upstream/rtl/T80/T80.vhd:276:93 */
  assign n234 = {n233, r};
  /*# upstream/rtl/T80/T80.vhd:276:115 */
  assign n235 = {n234, i};
  /*# upstream/rtl/T80/T80.vhd:276:119 */
  assign n236 = {n235, fp};
  /*# upstream/rtl/T80/T80.vhd:276:124 */
  assign n237 = {n236, ap};
  /*# upstream/rtl/T80/T80.vhd:276:129 */
  assign n238 = {n237, f};
  /*# upstream/rtl/T80/T80.vhd:276:133 */
  assign n239 = {n238, acc};
  /*# upstream/rtl/T80/T80.vhd:278:9 */
  t80_mcode_Brtl_0_0_1_2_3_4_5_6_7 mcode (
    .ir(ir),
    .iset(iset),
    .mcycle(mcycle),
    .f(f),
    .nmicycle(nmicycle),
    .intcycle(intcycle),
    .xy_state(xy_state),
    .r800_mode(r800_mode),
    .mcycles(mcode_n240),
    .tstates(mcode_n241),
    .prefix(mcode_n242),
    .inc_pc(mcode_n243),
    .inc_wz(mcode_n244),
    .incdec_16(mcode_n245),
    .read_to_reg(mcode_n246),
    .read_to_acc(mcode_n247),
    .set_busa_to(mcode_n248),
    .set_busb_to(mcode_n249),
    .alu_op(mcode_n250),
    .save_alu(mcode_n251),
    .rot_akku(mcode_n252),
    .preservec(mcode_n253),
    .arith16(mcode_n254),
    .set_addr_to(mcode_n255),
    .iorq(mcode_n256),
    .jump(mcode_n257),
    .jumpe(mcode_n258),
    .jumpxy(mcode_n259),
    .call(mcode_n260),
    .rstp(mcode_n261),
    .ldz(mcode_n262),
    .ldw(mcode_n263),
    .ldsphl(mcode_n264),
    .ldhlsp(mcode_n265),
    .addspdd(mcode_n266),
    .special_ld(mcode_n267),
    .exchangedh(mcode_n268),
    .exchangerp(mcode_n269),
    .exchangeaf(mcode_n270),
    .exchangers(mcode_n271),
    .exchangewh(mcode_n272),
    .i_djnz(mcode_n273),
    .i_cpl(mcode_n274),
    .i_ccf(mcode_n275),
    .i_scf(mcode_n276),
    .i_retn(mcode_n277),
    .i_bt(mcode_n278),
    .i_bc(mcode_n279),
    .i_btr(mcode_n280),
    .i_rld(mcode_n281),
    .i_rrd(mcode_n282),
    .i_inrc(mcode_n283),
    .i_mulub(mcode_n284),
    .i_mulu(mcode_n285),
    .setwz(mcode_n286),
    .setdi(mcode_n287),
    .setei(mcode_n288),
    .imode(mcode_n289),
    .halt(mcode_n290),
    .noread(mcode_n291),
    .write(mcode_n292),
    .no_pc(mcode_n293),
    .xybit_undoc(mcode_n294));
  /*# upstream/rtl/T80/T80.vhd:372:38 */
  assign n405 = ir[5:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:354:9 */
  t80_alu_Brtl_0_0_1_2_3_4_5_6_7 alu (
    .arith16(arith16_r),
    .z16(z16_r),
    .wz(wz),
    .xy_state(xy_state),
    .alu_op(alu_op_r),
    .rot_akku(rot_akku),
    .ir(n405),
    .iset(iset),
    .busa(busa),
    .busb(busb),
    .f_in(f),
    .q(alu_n406),
    .f_out(alu_n407));
  /*# upstream/rtl/T80/T80.vhd:380:26 */
  assign n412 = ~busack;
  /*# upstream/rtl/T80/T80.vhd:380:22 */
  assign n413 = cen & n412;
  /*# upstream/rtl/T80/T80.vhd:382:34 */
  assign n415 = tstate == tstates;
  /*# upstream/rtl/T80/T80.vhd:382:22 */
  assign n416 = n415 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:384:46 */
  assign n420 = xy_state != 2'b00;
  /*# upstream/rtl/T80/T80.vhd:384:65 */
  assign n421 = ~xy_ind;
  /*# upstream/rtl/T80/T80.vhd:384:54 */
  assign n422 = n421 & n420;
  /*# upstream/rtl/T80/T80.vhd:385:71 */
  assign n424 = set_addr_to == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:386:65 */
  assign n426 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:386:80 */
  assign n428 = ir == 8'b11001011;
  /*# upstream/rtl/T80/T80.vhd:386:73 */
  assign n429 = n428 & n426;
  /*# upstream/rtl/T80/T80.vhd:385:78 */
  assign n430 = n424 | n429;
  /*# upstream/rtl/T80/T80.vhd:387:65 */
  assign n432 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:387:80 */
  assign n434 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80.vhd:387:73 */
  assign n435 = n434 & n432;
  /*# upstream/rtl/T80/T80.vhd:386:94 */
  assign n436 = n430 | n435;
  /*# upstream/rtl/T80/T80.vhd:384:71 */
  assign n437 = n436 & n422;
  /*# upstream/rtl/T80/T80.vhd:384:32 */
  assign n438 = n437 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:389:26 */
  assign n440 = exchangerp ? busb : n442;
  /*# upstream/rtl/T80/T80.vhd:390:40 */
  assign n441 = ~save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:389:48 */
  assign n442 = n441 ? di_reg : alu_q;
  /*# upstream/rtl/T80/T80.vhd:400:28 */
  assign n450 = ~reset_n;
  /*# upstream/rtl/T80/T80.vhd:441:43 */
  assign n452 = dir[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:442:43 */
  assign n453 = dir[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:443:43 */
  assign n454 = dir[23:16]; // extract
  /*# upstream/rtl/T80/T80.vhd:444:43 */
  assign n455 = dir[31:24]; // extract
  /*# upstream/rtl/T80/T80.vhd:445:43 */
  assign n456 = dir[39:32]; // extract
  /*# upstream/rtl/T80/T80.vhd:446:52 */
  assign n457 = dir[47:40]; // extract
  /*# upstream/rtl/T80/T80.vhd:447:52 */
  assign n458 = dir[63:48]; // extract
  /*# upstream/rtl/T80/T80.vhd:448:52 */
  assign n459 = dir[79:64]; // extract
  /*# upstream/rtl/T80/T80.vhd:449:41 */
  assign n460 = dir[79:64]; // extract
  /*# upstream/rtl/T80/T80.vhd:450:47 */
  assign n461 = dir[209:208]; // extract
  /*# upstream/rtl/T80/T80.vhd:459:60 */
  assign n463 = mcycle == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:459:49 */
  assign n464 = n463 & ldhlsp;
  /*# upstream/rtl/T80/T80.vhd:459:79 */
  assign n466 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:459:68 */
  assign n467 = n466 & n464;
  /*# upstream/rtl/T80/T80.vhd:460:66 */
  assign n468 = sp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:460:63 */
  assign n470 = {1'b0, n468};
  /*# upstream/rtl/T80/T80.vhd:460:92 */
  assign n472 = {1'b0, save_mux};
  /*# upstream/rtl/T80/T80.vhd:460:79 */
  assign n473 = n470 + n472;
  /*# upstream/rtl/T80/T80.vhd:461:66 */
  assign n474 = sp[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:461:63 */
  assign n476 = {1'b0, n474};
  /*# upstream/rtl/T80/T80.vhd:461:101 */
  assign n477 = save_mux[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:461:92 */
  assign n479 = {1'b0, n477};
  /*# upstream/rtl/T80/T80.vhd:461:79 */
  assign n480 = n476 + n479;
  /*# upstream/rtl/T80/T80.vhd:464:60 */
  assign n483 = n480[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:465:60 */
  assign n484 = n473[8]; // extract
  /*# upstream/rtl/T80/T80.vhd:459:33 */
  assign n485 = {1'b0, n484};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n486 = f[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:459:33 */
  assign n487 = n467 ? n485 : n486;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n488 = f[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:459:33 */
  assign n489 = n467 ? n483 : n488;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n490 = f[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:459:33 */
  assign n491 = n467 ? 1'b0 : n490;
  /*# upstream/rtl/T80/T80.vhd:468:61 */
  assign n495 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:468:50 */
  assign n496 = n495 & addspdd;
  /*# upstream/rtl/T80/T80.vhd:469:66 */
  assign n497 = sp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:469:63 */
  assign n499 = {1'b0, n497};
  /*# upstream/rtl/T80/T80.vhd:469:92 */
  assign n501 = {1'b0, save_mux};
  /*# upstream/rtl/T80/T80.vhd:469:79 */
  assign n502 = n499 + n501;
  /*# upstream/rtl/T80/T80.vhd:470:66 */
  assign n503 = sp[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:470:63 */
  assign n505 = {1'b0, n503};
  /*# upstream/rtl/T80/T80.vhd:470:101 */
  assign n506 = save_mux[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:470:92 */
  assign n508 = {1'b0, n506};
  /*# upstream/rtl/T80/T80.vhd:470:79 */
  assign n509 = n505 + n508;
  /*# upstream/rtl/T80/T80.vhd:473:60 */
  assign n512 = n509[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:474:60 */
  assign n513 = n502[8]; // extract
  /*# upstream/rtl/T80/T80.vhd:468:33 */
  assign n514 = {1'b0, n513};
  /*# upstream/rtl/T80/T80.vhd:468:33 */
  assign n515 = n496 ? n514 : n487;
  /*# upstream/rtl/T80/T80.vhd:468:33 */
  assign n516 = n496 ? n512 : n489;
  /*# upstream/rtl/T80/T80.vhd:468:33 */
  assign n517 = n496 ? 1'b0 : n491;
  /*# upstream/rtl/T80/T80.vhd:479:45 */
  assign n521 = imode != 2'b11;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n522 = n1352 ? imode : istatus;
  /*# upstream/rtl/T80/T80.vhd:485:41 */
  assign n524 = iset == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:485:58 */
  assign n525 = alu_op[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:485:62 */
  assign n526 = ~n525;
  /*# upstream/rtl/T80/T80.vhd:485:48 */
  assign n527 = n526 & n524;
  /*# upstream/rtl/T80/T80.vhd:485:78 */
  assign n528 = alu_op[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:485:68 */
  assign n529 = n528 & n527;
  /*# upstream/rtl/T80/T80.vhd:485:99 */
  assign n531 = mcycle == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:485:88 */
  assign n532 = n531 & n529;
  /*# upstream/rtl/T80/T80.vhd:485:33 */
  assign n535 = n532 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:491:44 */
  assign n537 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:491:62 */
  assign n538 = tstate[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:66 */
  assign n539 = ~n538;
  /*# upstream/rtl/T80/T80.vhd:491:52 */
  assign n540 = n539 & n537;
  /*# upstream/rtl/T80/T80.vhd:494:51 */
  assign n542 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:494:55 */
  assign n543 = wait_n & n542;
  /*# upstream/rtl/T80/T80.vhd:498:75 */
  assign n544 = r[6:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:498:88 */
  assign n546 = n544 + 7'b0000001;
  /*# upstream/rtl/T80/T80.vhd:501:57 */
  assign n547 = ~jump;
  /*# upstream/rtl/T80/T80.vhd:501:72 */
  assign n548 = ~call;
  /*# upstream/rtl/T80/T80.vhd:501:63 */
  assign n549 = n548 & n547;
  /*# upstream/rtl/T80/T80.vhd:501:91 */
  assign n550 = ~nmicycle;
  /*# upstream/rtl/T80/T80.vhd:501:78 */
  assign n551 = n550 & n549;
  /*# upstream/rtl/T80/T80.vhd:501:110 */
  assign n552 = ~intcycle;
  /*# upstream/rtl/T80/T80.vhd:501:97 */
  assign n553 = n552 & n551;
  /*# upstream/rtl/T80/T80.vhd:501:139 */
  assign n554 = halt_ff | halt;
  /*# upstream/rtl/T80/T80.vhd:501:120 */
  assign n555 = ~n554;
  /*# upstream/rtl/T80/T80.vhd:501:116 */
  assign n556 = n555 & n553;
  /*# upstream/rtl/T80/T80.vhd:502:66 */
  assign n558 = pc + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n559 = n608 ? n558 : pc;
  /*# upstream/rtl/T80/T80.vhd:505:79 */
  assign n561 = istatus == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:505:67 */
  assign n562 = n561 & intcycle;
  /*# upstream/rtl/T80/T80.vhd:507:100 */
  assign n564 = istatus == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:507:88 */
  assign n565 = n564 & intcycle;
  /*# upstream/rtl/T80/T80.vhd:507:69 */
  assign n566 = halt_ff | n565;
  /*# upstream/rtl/T80/T80.vhd:507:108 */
  assign n567 = n566 | nmicycle;
  /*# upstream/rtl/T80/T80.vhd:507:49 */
  assign n569 = n567 ? 8'b00000000 : dinst;
  /*# upstream/rtl/T80/T80.vhd:505:49 */
  assign n571 = n562 ? 8'b11111111 : n569;
  /*# upstream/rtl/T80/T80.vhd:513:62 */
  assign n573 = intcycle & 1'b1;
  /*# upstream/rtl/T80/T80.vhd:513:93 */
  assign n575 = istatus == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:513:81 */
  assign n576 = n575 & n573;
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign n577 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n578 = n610 ? dinst : n577;
  /*# upstream/rtl/T80/T80.vhd:519:59 */
  assign n580 = prefix != 2'b00;
  /*# upstream/rtl/T80/T80.vhd:520:67 */
  assign n582 = prefix == 2'b11;
  /*# upstream/rtl/T80/T80.vhd:521:70 */
  assign n583 = ir[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:521:65 */
  assign n586 = n583 ? 2'b10 : 2'b01;
  /*# upstream/rtl/T80/T80.vhd:527:75 */
  assign n588 = prefix == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:527:65 */
  assign n590 = n588 ? 2'b00 : xy_state;
  /*# upstream/rtl/T80/T80.vhd:527:65 */
  assign n592 = n588 ? 1'b0 : xy_ind;
  /*# upstream/rtl/T80/T80.vhd:520:57 */
  assign n594 = n582 ? 2'b00 : prefix;
  /*# upstream/rtl/T80/T80.vhd:520:57 */
  assign n595 = n582 ? n586 : n590;
  /*# upstream/rtl/T80/T80.vhd:520:57 */
  assign n596 = n582 ? xy_ind : n592;
  /*# upstream/rtl/T80/T80.vhd:519:49 */
  assign n598 = n580 ? n594 : 2'b00;
  /*# upstream/rtl/T80/T80.vhd:519:49 */
  assign n601 = n580 ? n595 : 2'b00;
  /*# upstream/rtl/T80/T80.vhd:519:49 */
  assign n603 = n580 ? n596 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n604 = {i, r};
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n605 = n543 ? n604 : n2342;
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n606 = r[6:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n607 = n1084 ? n546 : n606;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n608 = n556 & n543;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n610 = n576 & n543;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n611 = n543 ? n571 : ir;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n612 = n543 ? n598 : iset;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n613 = n1353 ? n601 : xy_state;
  /*# upstream/rtl/T80/T80.vhd:494:41 */
  assign n614 = n543 ? n603 : xy_ind;
  /*# upstream/rtl/T80/T80.vhd:542:51 */
  assign n616 = mcycle == 3'b110;
  /*# upstream/rtl/T80/T80.vhd:544:59 */
  assign n618 = prefix == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:542:41 */
  assign n620 = n621 ? 2'b01 : iset;
  /*# upstream/rtl/T80/T80.vhd:542:41 */
  assign n621 = n618 & n616;
  /*# upstream/rtl/T80/T80.vhd:542:41 */
  assign n623 = n616 ? 1'b1 : xy_ind;
  /*# upstream/rtl/T80/T80.vhd:550:64 */
  assign n624 = i_bt | i_bc;
  /*# upstream/rtl/T80/T80.vhd:550:72 */
  assign n625 = n624 | i_btr;
  /*# upstream/rtl/T80/T80.vhd:550:86 */
  assign n626 = ~no_btr;
  /*# upstream/rtl/T80/T80.vhd:550:82 */
  assign n627 = n625 & n626;
  /*# upstream/rtl/T80/T80.vhd:554:76 */
  assign n628 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:556:86 */
  assign n629 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:560:66 */
  assign n630 = call | rstp;
  /*# upstream/rtl/T80/T80.vhd:563:62 */
  assign n631 = mcycle == mcycles;
  /*# upstream/rtl/T80/T80.vhd:563:72 */
  assign n632 = nmicycle & n631;
  /*# upstream/rtl/T80/T80.vhd:566:78 */
  assign n634 = mcycle == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:566:67 */
  assign n636 = n634 & 1'b1;
  /*# upstream/rtl/T80/T80.vhd:566:87 */
  assign n638 = n636 | 1'b0;
  /*# upstream/rtl/T80/T80.vhd:567:57 */
  assign n639 = intcycle & n638;
  /*# upstream/rtl/T80/T80.vhd:567:88 */
  assign n641 = istatus == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:567:76 */
  assign n642 = n641 & n639;
  /*# upstream/rtl/T80/T80.vhd:569:76 */
  assign n643 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:571:86 */
  assign n644 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:575:77 */
  assign n646 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:578:73 */
  assign n647 = nextis_xy_fetch ? pc : wz;
  /*# upstream/rtl/T80/T80.vhd:575:65 */
  assign n648 = n646 ? regbusc : n647;
  /*# upstream/rtl/T80/T80.vhd:574:57 */
  assign n650 = set_addr_to == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:595:76 */
  assign n651 = {acc, di_reg};
  /*# upstream/rtl/T80/T80.vhd:595:86 */
  assign n654 = n651 + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:584:57 */
  assign n656 = set_addr_to == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:596:57 */
  assign n658 = set_addr_to == 3'b101;
  /*# upstream/rtl/T80/T80.vhd:605:82 */
  assign n660 = setwz == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:606:95 */
  assign n663 = regbusc + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:605:73 */
  assign n664 = n660 ? n663 : wz;
  /*# upstream/rtl/T80/T80.vhd:608:82 */
  assign n666 = setwz == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:609:106 */
  assign n667 = regbusc[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:609:119 */
  assign n670 = n667 + 8'b00000001;
  /*# upstream/rtl/T80/T80.vhd:608:73 */
  assign n671 = {acc, n670};
  /*# upstream/rtl/T80/T80.vhd:608:73 */
  assign n672 = n666 ? n671 : n664;
  /*# upstream/rtl/T80/T80.vhd:598:57 */
  assign n674 = set_addr_to == 3'b000;
  /*# upstream/rtl/T80/T80.vhd:615:74 */
  assign n676 = setwz == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:616:98 */
  assign n677 = regbusc[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:616:111 */
  assign n680 = n677 + 8'b00000001;
  /*# upstream/rtl/T80/T80.vhd:615:65 */
  assign n681 = {acc, n680};
  /*# upstream/rtl/T80/T80.vhd:615:65 */
  assign n682 = n676 ? n681 : wz;
  /*# upstream/rtl/T80/T80.vhd:613:57 */
  assign n684 = set_addr_to == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:621:108 */
  assign n686 = wz + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:624:92 */
  assign n687 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:625:82 */
  assign n689 = setwz == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:626:101 */
  assign n690 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:626:114 */
  assign n693 = n690 + 8'b00000001;
  /*# upstream/rtl/T80/T80.vhd:625:73 */
  assign n694 = {acc, n693};
  /*# upstream/rtl/T80/T80.vhd:625:73 */
  assign n695 = n689 ? n694 : wz;
  /*# upstream/rtl/T80/T80.vhd:620:65 */
  assign n696 = {di_reg, n687};
  /*# upstream/rtl/T80/T80.vhd:620:65 */
  assign n697 = inc_wz ? n686 : n696;
  /*# upstream/rtl/T80/T80.vhd:620:65 */
  assign n698 = inc_wz ? wz : n695;
  /*# upstream/rtl/T80/T80.vhd:619:57 */
  assign n700 = set_addr_to == 3'b110;
  /*# upstream/rtl/T80/T80.vhd:631:73 */
  assign n702 = iset == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:631:86 */
  assign n703 = ir[7:4]; // extract
  /*# upstream/rtl/T80/T80.vhd:631:99 */
  assign n705 = n703 == 4'b1011;
  /*# upstream/rtl/T80/T80.vhd:631:80 */
  assign n706 = n705 & n702;
  /*# upstream/rtl/T80/T80.vhd:631:112 */
  assign n707 = ir[2:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:631:125 */
  assign n709 = n707 == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:631:106 */
  assign n710 = n709 & n706;
  /*# upstream/rtl/T80/T80.vhd:631:143 */
  assign n712 = mcycle == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:631:132 */
  assign n713 = n712 & n710;
  /*# upstream/rtl/T80/T80.vhd:631:158 */
  assign n714 = ~no_btr;
  /*# upstream/rtl/T80/T80.vhd:631:147 */
  assign n715 = n714 & n713;
  /*# upstream/rtl/T80/T80.vhd:634:77 */
  assign n716 = ~no_pc;
  /*# upstream/rtl/T80/T80.vhd:634:83 */
  assign n717 = n716 | no_btr;
  /*# upstream/rtl/T80/T80.vhd:634:116 */
  assign n718 = incdecz & i_djnz;
  /*# upstream/rtl/T80/T80.vhd:634:99 */
  assign n719 = n717 | n718;
  /*# upstream/rtl/T80/T80.vhd:634:135 */
  assign n721 = n719 | 1'b0;
  /*# upstream/rtl/T80/T80.vhd:634:65 */
  assign n722 = n721 ? pc : n2342;
  /*# upstream/rtl/T80/T80.vhd:631:65 */
  assign n723 = n715 ? regbusa_r : n722;
  /*# upstream/rtl/T80/T80.vhd:573:57 */
  assign n724 = {n700, n684, n674, n658, n656, n650};
  /*# upstream/rtl/T80/T80.vhd:575:65 */
  assign n725 = n648[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:138:16 */
  assign n726 = sp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign n727 = regbusc[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign n728 = regbusc[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:620:65 */
  assign n729 = n697[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:631:65 */
  assign n730 = n723[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:573:57 */
  always @*
    case (n724)
      6'b100000: n731 = n729;
      6'b010000: n731 = n728;
      6'b001000: n731 = n727;
      6'b000100: n731 = n726;
      6'b000010: n731 = di_reg;
      6'b000001: n731 = n725;
      default: n731 = n730;
    endcase
  /*# upstream/rtl/T80/T80.vhd:575:65 */
  assign n732 = n648[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:138:16 */
  assign n733 = sp[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign n734 = regbusc[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign n735 = regbusc[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:620:65 */
  assign n736 = n697[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:631:65 */
  assign n737 = n723[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:573:57 */
  always @*
    case (n724)
      6'b100000: n738 = n736;
      6'b010000: n738 = n735;
      6'b001000: n738 = n734;
      6'b000100: n738 = n733;
      6'b000010: n738 = acc;
      6'b000001: n738 = n732;
      default: n738 = n737;
    endcase
  /*# upstream/rtl/T80/T80.vhd:573:57 */
  always @*
    case (n724)
      6'b100000: n739 = n698;
      6'b010000: n739 = n682;
      6'b001000: n739 = n672;
      6'b000100: n739 = wz;
      6'b000010: n739 = n654;
      6'b000001: n739 = wz;
      default: n739 = wz;
    endcase
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n740 = {n738, n731};
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n741 = {i, n643};
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n742 = n642 ? n741 : n740;
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n743 = {i, n644};
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n744 = n642 ? n743 : pc;
  /*# upstream/rtl/T80/T80.vhd:566:49 */
  assign n745 = n642 ? wz : n739;
  /*# upstream/rtl/T80/T80.vhd:563:49 */
  assign n747 = n632 ? 16'b0000000001100110 : n742;
  /*# upstream/rtl/T80/T80.vhd:563:49 */
  assign n749 = n632 ? 16'b0000000001100110 : n744;
  /*# upstream/rtl/T80/T80.vhd:563:49 */
  assign n750 = n632 ? wz : n745;
  /*# upstream/rtl/T80/T80.vhd:560:49 */
  assign n751 = n630 ? wz : n747;
  /*# upstream/rtl/T80/T80.vhd:560:49 */
  assign n752 = n630 ? wz : n749;
  /*# upstream/rtl/T80/T80.vhd:560:49 */
  assign n753 = n630 ? wz : n750;
  /*# upstream/rtl/T80/T80.vhd:557:49 */
  assign n754 = jumpxy ? regbusc : n751;
  /*# upstream/rtl/T80/T80.vhd:557:49 */
  assign n755 = jumpxy ? regbusc : n752;
  /*# upstream/rtl/T80/T80.vhd:557:49 */
  assign n756 = jumpxy ? wz : n753;
  /*# upstream/rtl/T80/T80.vhd:552:49 */
  assign n757 = {di_reg, n628};
  /*# upstream/rtl/T80/T80.vhd:552:49 */
  assign n758 = jump ? n757 : n754;
  /*# upstream/rtl/T80/T80.vhd:552:49 */
  assign n759 = {di_reg, n629};
  /*# upstream/rtl/T80/T80.vhd:552:49 */
  assign n760 = jump ? n759 : n755;
  /*# upstream/rtl/T80/T80.vhd:552:49 */
  assign n761 = jump ? wz : n756;
  /*# upstream/rtl/T80/T80.vhd:640:58 */
  assign n763 = setwz == 2'b11;
  /*# upstream/rtl/T80/T80.vhd:640:49 */
  assign n764 = n763 ? id16 : n761;
  /*# upstream/rtl/T80/T80.vhd:669:72 */
  assign n765 = ~acc;
  /*# upstream/rtl/T80/T80.vhd:670:85 */
  assign n766 = acc[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:670:78 */
  assign n767 = ~n766;
  /*# upstream/rtl/T80/T80.vhd:672:85 */
  assign n769 = acc[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:672:78 */
  assign n770 = ~n769;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n772 = n852 ? n765 : acc;
  /*# upstream/rtl/T80/T80.vhd:667:57 */
  assign n773 = {n767, 1'b1, n770};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n774 = n515[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:667:57 */
  assign n775 = i_cpl ? 1'b1 : n774;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n776 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n777 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n778 = {n777, n516, n776};
  /*# upstream/rtl/T80/T80.vhd:667:57 */
  assign n779 = i_cpl ? n773 : n778;
  /*# upstream/rtl/T80/T80.vhd:678:83 */
  assign n780 = f[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:678:78 */
  assign n781 = ~n780;
  /*# upstream/rtl/T80/T80.vhd:679:81 */
  assign n782 = acc[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:679:90 */
  assign n783 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:679:112 */
  assign n784 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:679:103 */
  assign n785 = ~n784;
  /*# upstream/rtl/T80/T80.vhd:679:99 */
  assign n786 = n783 & n785;
  /*# upstream/rtl/T80/T80.vhd:679:85 */
  assign n787 = n782 | n786;
  /*# upstream/rtl/T80/T80.vhd:680:79 */
  assign n788 = f[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:681:81 */
  assign n789 = acc[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:681:90 */
  assign n790 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:681:112 */
  assign n791 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:681:103 */
  assign n792 = ~n791;
  /*# upstream/rtl/T80/T80.vhd:681:99 */
  assign n793 = n790 & n792;
  /*# upstream/rtl/T80/T80.vhd:681:85 */
  assign n794 = n789 | n793;
  /*# upstream/rtl/T80/T80.vhd:683:85 */
  assign n796 = acc[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:683:94 */
  assign n797 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:683:116 */
  assign n798 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:683:107 */
  assign n799 = ~n798;
  /*# upstream/rtl/T80/T80.vhd:683:103 */
  assign n800 = n797 & n799;
  /*# upstream/rtl/T80/T80.vhd:683:89 */
  assign n801 = n796 | n800;
  /*# upstream/rtl/T80/T80.vhd:684:85 */
  assign n802 = acc[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:684:94 */
  assign n803 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:684:116 */
  assign n804 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:684:107 */
  assign n805 = ~n804;
  /*# upstream/rtl/T80/T80.vhd:684:103 */
  assign n806 = n803 & n805;
  /*# upstream/rtl/T80/T80.vhd:684:89 */
  assign n807 = n802 | n806;
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n808 = {1'b0, n781};
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n809 = {n787, n788, n794};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n810 = n515[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n811 = {n775, n810};
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n812 = i_ccf ? n808 : n811;
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n813 = i_ccf ? n809 : n779;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n814 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n815 = i_ccf ? n807 : n814;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n816 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:675:57 */
  assign n817 = i_ccf ? n801 : n816;
  /*# upstream/rtl/T80/T80.vhd:690:81 */
  assign n819 = acc[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:690:90 */
  assign n820 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:690:112 */
  assign n821 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:690:103 */
  assign n822 = ~n821;
  /*# upstream/rtl/T80/T80.vhd:690:99 */
  assign n823 = n820 & n822;
  /*# upstream/rtl/T80/T80.vhd:690:85 */
  assign n824 = n819 | n823;
  /*# upstream/rtl/T80/T80.vhd:692:81 */
  assign n826 = acc[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:692:90 */
  assign n827 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:692:112 */
  assign n828 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:692:103 */
  assign n829 = ~n828;
  /*# upstream/rtl/T80/T80.vhd:692:99 */
  assign n830 = n827 & n829;
  /*# upstream/rtl/T80/T80.vhd:692:85 */
  assign n831 = n826 | n830;
  /*# upstream/rtl/T80/T80.vhd:694:85 */
  assign n833 = acc[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:694:94 */
  assign n834 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:694:116 */
  assign n835 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:694:107 */
  assign n836 = ~n835;
  /*# upstream/rtl/T80/T80.vhd:694:103 */
  assign n837 = n834 & n836;
  /*# upstream/rtl/T80/T80.vhd:694:89 */
  assign n838 = n833 | n837;
  /*# upstream/rtl/T80/T80.vhd:695:85 */
  assign n839 = acc[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:695:94 */
  assign n840 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:695:116 */
  assign n841 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:695:107 */
  assign n842 = ~n841;
  /*# upstream/rtl/T80/T80.vhd:695:103 */
  assign n843 = n840 & n842;
  /*# upstream/rtl/T80/T80.vhd:695:89 */
  assign n844 = n839 | n843;
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n845 = {1'b0, 1'b1};
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n846 = {n824, 1'b0, n831};
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n847 = i_scf ? n845 : n812;
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n848 = i_scf ? n846 : n813;
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n849 = i_scf ? n844 : n815;
  /*# upstream/rtl/T80/T80.vhd:686:57 */
  assign n850 = i_scf ? n838 : n817;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n851 = t_res ? n758 : n2342;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n852 = i_cpl & t_res;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n853 = t_res ? n847 : n515;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n854 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n855 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n856 = {n855, n516, n854};
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n857 = t_res ? n848 : n856;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n858 = t_res ? n760 : pc;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n859 = t_res ? n764 : wz;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n860 = t_res ? n627 : btr_r;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n861 = t_res ? i_btr : btr_r2;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n862 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n863 = t_res ? n849 : n862;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n864 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n865 = t_res ? n850 : n864;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n867 = t_res ? alu_op : 4'b0000;
  /*# upstream/rtl/T80/T80.vhd:549:41 */
  assign n869 = t_res ? save_alu : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:700:52 */
  assign n871 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:700:56 */
  assign n872 = i_btr & n871;
  /*# upstream/rtl/T80/T80.vhd:700:78 */
  assign n873 = ir[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:700:72 */
  assign n874 = n873 & n872;
  /*# upstream/rtl/T80/T80.vhd:700:100 */
  assign n876 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:700:104 */
  assign n877 = i_btr & n876;
  /*# upstream/rtl/T80/T80.vhd:700:126 */
  assign n878 = ir[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:700:130 */
  assign n879 = ~n878;
  /*# upstream/rtl/T80/T80.vhd:700:120 */
  assign n880 = n879 & n877;
  /*# upstream/rtl/T80/T80.vhd:700:89 */
  assign n881 = n874 | n880;
  /*# upstream/rtl/T80/T80.vhd:703:54 */
  assign n882 = ir[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:703:58 */
  assign n883 = ~n882;
  /*# upstream/rtl/T80/T80.vhd:704:69 */
  assign n885 = {1'b0, di_reg};
  /*# upstream/rtl/T80/T80.vhd:704:90 */
  assign n886 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:704:86 */
  assign n888 = {1'b0, n886};
  /*# upstream/rtl/T80/T80.vhd:704:79 */
  assign n889 = n885 + n888;
  /*# upstream/rtl/T80/T80.vhd:706:69 */
  assign n891 = {1'b0, di_reg};
  /*# upstream/rtl/T80/T80.vhd:706:109 */
  assign n892 = id16[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:706:86 */
  assign n894 = {1'b0, n892};
  /*# upstream/rtl/T80/T80.vhd:706:79 */
  assign n895 = n891 + n894;
  /*# upstream/rtl/T80/T80.vhd:703:49 */
  assign n896 = n883 ? n889 : n895;
  /*# upstream/rtl/T80/T80.vhd:708:68 */
  assign n897 = di_reg[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:709:65 */
  assign n898 = n896[8]; // extract
  /*# upstream/rtl/T80/T80.vhd:710:65 */
  assign n899 = n896[8]; // extract
  /*# upstream/rtl/T80/T80.vhd:711:61 */
  assign n901 = n896 & 9'b000000111;
  /*# upstream/rtl/T80/T80.vhd:711:86 */
  assign n903 = {1'b0, busa};
  /*# upstream/rtl/T80/T80.vhd:711:78 */
  assign n904 = n901 ^ n903;
  /*# upstream/rtl/T80/T80.vhd:712:70 */
  assign n905 = n904[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:81 */
  assign n906 = n904[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:74 */
  assign n907 = n905 ^ n906;
  /*# upstream/rtl/T80/T80.vhd:712:92 */
  assign n908 = n904[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:85 */
  assign n909 = n907 ^ n908;
  /*# upstream/rtl/T80/T80.vhd:712:103 */
  assign n910 = n904[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:96 */
  assign n911 = n909 ^ n910;
  /*# upstream/rtl/T80/T80.vhd:712:114 */
  assign n912 = n904[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:107 */
  assign n913 = n911 ^ n912;
  /*# upstream/rtl/T80/T80.vhd:712:125 */
  assign n914 = n904[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:118 */
  assign n915 = n913 ^ n914;
  /*# upstream/rtl/T80/T80.vhd:712:136 */
  assign n916 = n904[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:129 */
  assign n917 = n915 ^ n916;
  /*# upstream/rtl/T80/T80.vhd:712:147 */
  assign n918 = n904[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:712:140 */
  assign n919 = n917 ^ n918;
  /*# upstream/rtl/T80/T80.vhd:712:62 */
  assign n920 = ~n919;
  /*# upstream/rtl/T80/T80.vhd:700:41 */
  assign n921 = {n920, n897, n898};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n922 = f[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n923 = {n922, n853};
  /*# upstream/rtl/T80/T80.vhd:700:41 */
  assign n924 = n881 ? n921 : n923;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n925 = n857[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:700:41 */
  assign n926 = n881 ? n899 : n925;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n927 = n857[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n928 = n857[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:700:41 */
  assign n929 = n881 ? busa : last_b;
  /*# upstream/rtl/T80/T80.vhd:716:51 */
  assign n932 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:716:55 */
  assign n933 = wait_n & n932;
  /*# upstream/rtl/T80/T80.vhd:717:57 */
  assign n935 = iset == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:717:75 */
  assign n937 = mcycle == 3'b111;
  /*# upstream/rtl/T80/T80.vhd:717:64 */
  assign n938 = n937 & n935;
  /*# upstream/rtl/T80/T80.vhd:716:41 */
  assign n939 = n1014 ? dinst : ir;
  /*# upstream/rtl/T80/T80.vhd:721:83 */
  assign n940 = {{8{di_reg[7]}}, di_reg}; // sext
  /*# upstream/rtl/T80/T80.vhd:721:83 */
  assign n941 = pc + n940;
  /*# upstream/rtl/T80/T80.vhd:722:91 */
  assign n942 = {{8{di_reg[7]}}, di_reg}; // sext
  /*# upstream/rtl/T80/T80.vhd:722:91 */
  assign n943 = pc + n942;
  /*# upstream/rtl/T80/T80.vhd:724:66 */
  assign n945 = pc + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:723:49 */
  assign n946 = inc_pc ? n945 : n858;
  /*# upstream/rtl/T80/T80.vhd:720:49 */
  assign n947 = jumpe ? n941 : n946;
  /*# upstream/rtl/T80/T80.vhd:720:49 */
  assign n948 = jumpe ? n943 : n859;
  /*# upstream/rtl/T80/T80.vhd:727:70 */
  assign n950 = pc - 16'b0000000000000010;
  /*# upstream/rtl/T80/T80.vhd:729:83 */
  assign n953 = pc - 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:730:76 */
  assign n954 = n950[11]; // extract
  /*# upstream/rtl/T80/T80.vhd:731:76 */
  assign n955 = n950[13]; // extract
  /*# upstream/rtl/T80/T80.vhd:736:69 */
  assign n956 = f[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:737:77 */
  assign n957 = f[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:738:105 */
  assign n958 = last_b[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:738:118 */
  assign n959 = last_b[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:738:109 */
  assign n960 = n958 | n959;
  /*# upstream/rtl/T80/T80.vhd:738:131 */
  assign n961 = last_b[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:738:122 */
  assign n962 = n960 | n961;
  /*# upstream/rtl/T80/T80.vhd:738:144 */
  assign n963 = last_b[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:738:135 */
  assign n964 = n962 | n963;
  /*# upstream/rtl/T80/T80.vhd:738:94 */
  assign n965 = ~n964;
  /*# upstream/rtl/T80/T80.vhd:739:93 */
  assign n968 = last_b - 8'b00000001;
  /*# upstream/rtl/T80/T80.vhd:741:100 */
  assign n969 = last_b[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:741:114 */
  assign n970 = last_b[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:741:104 */
  assign n971 = n969 & n970;
  /*# upstream/rtl/T80/T80.vhd:741:128 */
  assign n972 = last_b[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:741:118 */
  assign n973 = n971 & n972;
  /*# upstream/rtl/T80/T80.vhd:741:142 */
  assign n974 = last_b[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:741:132 */
  assign n975 = n973 & n974;
  /*# upstream/rtl/T80/T80.vhd:742:93 */
  assign n978 = last_b + 8'b00000001;
  /*# upstream/rtl/T80/T80.vhd:737:73 */
  assign n979 = n957 ? n965 : n975;
  /*# upstream/rtl/T80/T80.vhd:737:73 */
  assign n980 = n957 ? n968 : n978;
  /*# upstream/rtl/T80/T80.vhd:732:57 */
  assign n981 = n992 ? n979 : n926;
  /*# upstream/rtl/T80/T80.vhd:736:65 */
  assign n982 = n956 ? n980 : last_b;
  /*# upstream/rtl/T80/T80.vhd:746:79 */
  assign n983 = f[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:746:94 */
  assign n984 = n982[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:746:103 */
  assign n985 = n982[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:746:98 */
  assign n986 = n984 ^ n985;
  /*# upstream/rtl/T80/T80.vhd:746:112 */
  assign n987 = n982[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:746:107 */
  assign n988 = n986 ^ n987;
  /*# upstream/rtl/T80/T80.vhd:746:88 */
  assign n989 = n983 ^ n988;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n990 = n924[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:732:57 */
  assign n991 = btr_r2 ? n989 : n990;
  /*# upstream/rtl/T80/T80.vhd:732:57 */
  assign n992 = n956 & btr_r2;
  /*# upstream/rtl/T80/T80.vhd:726:49 */
  assign n994 = {n955, n981, n954, n991};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n995 = n924[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n996 = {n927, n926, n928, n995};
  /*# upstream/rtl/T80/T80.vhd:726:49 */
  assign n997 = btr_r ? n994 : n996;
  /*# upstream/rtl/T80/T80.vhd:726:49 */
  assign n998 = btr_r ? n950 : n947;
  /*# upstream/rtl/T80/T80.vhd:726:49 */
  assign n999 = btr_r ? n953 : n948;
  /*# upstream/rtl/T80/T80.vhd:751:77 */
  assign n1002 = ir[5:3]; // extract
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign n1004 = n1003[15:6]; // extract
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign n1005 = n1003[2:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:749:49 */
  assign n1006 = {n1004, n1002, n1005};
  /*# upstream/rtl/T80/T80.vhd:749:49 */
  assign n1007 = rstp ? n1006 : n999;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1008 = n924[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1009 = {n927, n926, n928, n1008};
  /*# upstream/rtl/T80/T80.vhd:716:41 */
  assign n1010 = n933 ? n997 : n1009;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1011 = n924[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:716:41 */
  assign n1012 = n933 ? n998 : n858;
  /*# upstream/rtl/T80/T80.vhd:716:41 */
  assign n1013 = n933 ? n1007 : n859;
  /*# upstream/rtl/T80/T80.vhd:716:41 */
  assign n1014 = n938 & n933;
  /*# upstream/rtl/T80/T80.vhd:754:51 */
  assign n1018 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:754:66 */
  assign n1020 = mcycle == 3'b110;
  /*# upstream/rtl/T80/T80.vhd:754:55 */
  assign n1021 = n1020 & n1018;
  /*# upstream/rtl/T80/T80.vhd:755:88 */
  assign n1022 = {{8{di_reg[7]}}, di_reg}; // sext
  /*# upstream/rtl/T80/T80.vhd:755:88 */
  assign n1023 = regbusc + n1022;
  /*# upstream/rtl/T80/T80.vhd:754:41 */
  assign n1024 = n1021 ? n1023 : n1013;
  /*# upstream/rtl/T80/T80.vhd:758:51 */
  assign n1026 = mcycle == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:758:70 */
  assign n1028 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:758:59 */
  assign n1029 = n1028 & n1026;
  /*# upstream/rtl/T80/T80.vhd:758:85 */
  assign n1030 = ~no_btr;
  /*# upstream/rtl/T80/T80.vhd:758:74 */
  assign n1031 = n1030 & n1029;
  /*# upstream/rtl/T80/T80.vhd:759:63 */
  assign n1032 = i_bt | i_bc;
  /*# upstream/rtl/T80/T80.vhd:760:83 */
  assign n1035 = pc - 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:758:41 */
  assign n1036 = n1037 ? n1035 : n1024;
  /*# upstream/rtl/T80/T80.vhd:758:41 */
  assign n1037 = n1032 & n1031;
  /*# upstream/rtl/T80/T80.vhd:764:52 */
  assign n1039 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:764:56 */
  assign n1040 = wait_n & n1039;
  /*# upstream/rtl/T80/T80.vhd:764:85 */
  assign n1042 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:764:100 */
  assign n1044 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:764:89 */
  assign n1045 = n1044 & n1042;
  /*# upstream/rtl/T80/T80.vhd:764:74 */
  assign n1046 = n1040 | n1045;
  /*# upstream/rtl/T80/T80.vhd:765:61 */
  assign n1047 = incdec_16[2:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:765:74 */
  assign n1049 = n1047 == 3'b111;
  /*# upstream/rtl/T80/T80.vhd:766:69 */
  assign n1050 = incdec_16[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:767:74 */
  assign n1052 = sp - 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:769:74 */
  assign n1054 = sp + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:766:57 */
  assign n1055 = n1050 ? n1052 : n1054;
  /*# upstream/rtl/T80/T80.vhd:764:41 */
  assign n1056 = n1057 ? n1055 : sp;
  /*# upstream/rtl/T80/T80.vhd:764:41 */
  assign n1057 = n1049 & n1046;
  /*# upstream/rtl/T80/T80.vhd:774:69 */
  assign n1059 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:774:58 */
  assign n1060 = n1059 & addspdd;
  /*# upstream/rtl/T80/T80.vhd:776:74 */
  assign n1061 = {{8{save_mux[7]}}, save_mux}; // sext
  /*# upstream/rtl/T80/T80.vhd:776:74 */
  assign n1062 = sp + n1061;
  /*# upstream/rtl/T80/T80.vhd:774:41 */
  assign n1063 = n1060 ? n1062 : n1056;
  /*# upstream/rtl/T80/T80.vhd:774:41 */
  assign n1064 = n1060 ? sp : n1036;
  /*# upstream/rtl/T80/T80.vhd:779:41 */
  assign n1065 = ldsphl ? regbusc : n1063;
  /*# upstream/rtl/T80/T80.vhd:782:41 */
  assign n1066 = exchangeaf ? ap : n772;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1067 = f[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1068 = {n1067, n517, n1010, n1011};
  /*# upstream/rtl/T80/T80.vhd:782:41 */
  assign n1069 = exchangeaf ? fp : n1068;
  /*# upstream/rtl/T80/T80.vhd:782:41 */
  assign n1070 = exchangeaf ? acc : ap;
  /*# upstream/rtl/T80/T80.vhd:782:41 */
  assign n1071 = exchangeaf ? f : fp;
  /*# upstream/rtl/T80/T80.vhd:789:62 */
  assign n1072 = ~alternate;
  /*# upstream/rtl/T80/T80.vhd:788:41 */
  assign n1073 = exchangers ? n1072 : alternate;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1074 = n540 ? n605 : n851;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1075 = n540 ? acc : n1066;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1076 = f[3:2]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1077 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1078 = f[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1079 = {n1078, n517, n1077, n516, n1076, n515};
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1080 = n540 ? n1079 : n1069;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1081 = n540 ? ap : n1070;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1082 = n540 ? fp : n1071;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1084 = n543 & n540;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1085 = n540 ? sp : n1065;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1086 = n540 ? n559 : n1012;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1087 = n540 ? alternate : n1073;
  /*# upstream/rtl/T80/T80.vhd:774:41 */
  assign n1088 = n1064[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1089 = n540 ? n578 : n1088;
  /*# upstream/rtl/T80/T80.vhd:774:41 */
  assign n1090 = n1064[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign n1091 = wz[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1092 = n540 ? n1091 : n1090;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1093 = n540 ? n611 : n939;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1094 = n540 ? n612 : n620;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1095 = n543 & n540;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1096 = n540 ? n614 : n623;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1097 = n540 ? btr_r : n860;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1098 = n540 ? btr_r2 : n861;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1099 = n540 ? last_b : n929;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1100 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1101 = n540 ? n1100 : n863;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1102 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1103 = n540 ? n1102 : n865;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1105 = n540 ? 4'b0000 : n867;
  /*# upstream/rtl/T80/T80.vhd:491:33 */
  assign n1108 = n540 ? 1'b0 : n869;
  /*# upstream/rtl/T80/T80.vhd:793:43 */
  assign n1114 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:794:41 */
  assign n1115 = ldz ? di_reg : n1089;
  /*# upstream/rtl/T80/T80.vhd:797:41 */
  assign n1116 = ldw ? di_reg : n1092;
  /*# upstream/rtl/T80/T80.vhd:801:54 */
  assign n1117 = special_ld[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:64 */
  assign n1118 = special_ld[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:806:71 */
  assign n1119 = i[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:808:62 */
  assign n1121 = i == 8'b00000000;
  /*# upstream/rtl/T80/T80.vhd:808:57 */
  assign n1124 = n1121 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:814:71 */
  assign n1125 = i[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:816:71 */
  assign n1127 = i[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:803:49 */
  assign n1130 = n1118 == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:823:71 */
  assign n1131 = r[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:825:62 */
  assign n1133 = r == 8'b00000000;
  /*# upstream/rtl/T80/T80.vhd:825:57 */
  assign n1136 = n1133 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:831:71 */
  assign n1137 = r[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:833:71 */
  assign n1139 = r[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:820:49 */
  assign n1142 = n1118 == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:836:49 */
  assign n1144 = n1118 == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  assign n1145 = {n1144, n1142, n1130};
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1146 = n1075;
      3'b010: n1146 = r;
      3'b001: n1146 = i;
      default: n1146 = n1075;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1147 = n1080[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1148 = n1147;
      3'b010: n1148 = 1'b0;
      3'b001: n1148 = 1'b0;
      default: n1148 = n1147;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1149 = n1080[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1150 = n1149;
      3'b010: n1150 = inte_ff2;
      3'b001: n1150 = inte_ff2;
      default: n1150 = n1149;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1151 = n1080[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1152 = n1151;
      3'b010: n1152 = n1139;
      3'b001: n1152 = n1127;
      default: n1152 = n1151;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1153 = n1080[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1154 = n1153;
      3'b010: n1154 = 1'b0;
      3'b001: n1154 = 1'b0;
      default: n1154 = n1153;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1155 = n1080[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1156 = n1155;
      3'b010: n1156 = n1137;
      3'b001: n1156 = n1125;
      default: n1156 = n1155;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1157 = n1080[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1158 = n1157;
      3'b010: n1158 = n1136;
      3'b001: n1158 = n1124;
      default: n1158 = n1157;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1159 = n1080[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1160 = n1159;
      3'b010: n1160 = n1131;
      3'b001: n1160 = n1119;
      default: n1160 = n1159;
    endcase
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1161 = acc;
      3'b010: n1161 = i;
      3'b001: n1161 = i;
      default: n1161 = i;
    endcase
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1162 = r[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1163 = {n1162, n607};
  /*# upstream/rtl/T80/T80.vhd:802:49 */
  always @*
    case (n1145)
      3'b100: n1164 = n1163;
      3'b010: n1164 = n1163;
      3'b001: n1164 = n1163;
      default: n1164 = acc;
    endcase
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1165 = n1173 ? n1146 : n1075;
  /*# upstream/rtl/T80/T80.vhd:801:41 */
  assign n1166 = {n1160, n1158, n1156, n1154, n1152, n1150, n1148};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1167 = n1080[7:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1168 = n1175 ? n1166 : n1167;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1169 = n1344 ? n1161 : i;
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1170 = r[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1171 = {n1170, n607};
  /*# upstream/rtl/T80/T80.vhd:801:41 */
  assign n1172 = n1117 ? n1164 : n1171;
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1173 = n1117 & n1114;
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1175 = n1117 & n1114;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1176 = n1080[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1177 = n1117 & n1114;
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1178 = r[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:137:16 */
  assign n1179 = {n1178, n607};
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1180 = n1114 ? n1172 : n1179;
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1181 = {n1116, n1115};
  /*# upstream/rtl/T80/T80.vhd:155:16 */
  assign n1182 = {n1092, n1089};
  /*# upstream/rtl/T80/T80.vhd:793:33 */
  assign n1183 = n1114 ? n1181 : n1182;
  /*# upstream/rtl/T80/T80.vhd:844:44 */
  assign n1184 = ~i_djnz;
  /*# upstream/rtl/T80/T80.vhd:844:50 */
  assign n1185 = save_alu_r & n1184;
  /*# upstream/rtl/T80/T80.vhd:844:84 */
  assign n1187 = alu_op_r == 4'b1001;
  /*# upstream/rtl/T80/T80.vhd:844:72 */
  assign n1188 = n1185 | n1187;
  /*# upstream/rtl/T80/T80.vhd:853:71 */
  assign n1189 = f_out[7:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:854:64 */
  assign n1190 = ~preservec_r;
  /*# upstream/rtl/T80/T80.vhd:855:75 */
  assign n1191 = f_out[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:854:49 */
  assign n1192 = n1190 ? n1191 : n1176;
  /*# upstream/rtl/T80/T80.vhd:844:33 */
  assign n1193 = {n1189, n1192};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1194 = {n1168, n1176};
  /*# upstream/rtl/T80/T80.vhd:844:33 */
  assign n1195 = n1188 ? n1193 : n1194;
  /*# upstream/rtl/T80/T80.vhd:859:48 */
  assign n1196 = i_inrc & t_res;
  /*# upstream/rtl/T80/T80.vhd:862:60 */
  assign n1199 = di_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:863:60 */
  assign n1200 = di_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:864:63 */
  assign n1202 = di_reg == 8'b00000000;
  /*# upstream/rtl/T80/T80.vhd:864:41 */
  assign n1205 = n1202 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:869:60 */
  assign n1206 = di_reg[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:65 */
  assign n1207 = di_reg[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:79 */
  assign n1208 = di_reg[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:69 */
  assign n1209 = n1207 ^ n1208;
  /*# upstream/rtl/T80/T80.vhd:870:93 */
  assign n1210 = di_reg[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:83 */
  assign n1211 = n1209 ^ n1210;
  /*# upstream/rtl/T80/T80.vhd:870:107 */
  assign n1212 = di_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:97 */
  assign n1213 = n1211 ^ n1212;
  /*# upstream/rtl/T80/T80.vhd:871:55 */
  assign n1214 = di_reg[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:870:111 */
  assign n1215 = n1213 ^ n1214;
  /*# upstream/rtl/T80/T80.vhd:871:69 */
  assign n1216 = di_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:871:59 */
  assign n1217 = n1215 ^ n1216;
  /*# upstream/rtl/T80/T80.vhd:871:83 */
  assign n1218 = di_reg[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:871:73 */
  assign n1219 = n1217 ^ n1218;
  /*# upstream/rtl/T80/T80.vhd:871:97 */
  assign n1220 = di_reg[7]; // extract
  /*# upstream/rtl/T80/T80.vhd:871:87 */
  assign n1221 = n1219 ^ n1220;
  /*# upstream/rtl/T80/T80.vhd:870:54 */
  assign n1222 = ~n1221;
  /*# upstream/rtl/T80/T80.vhd:859:33 */
  assign n1223 = {n1206, n1205, n1200, 1'b0, n1199, n1222, 1'b0};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1224 = n1195[7:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:859:33 */
  assign n1225 = n1196 ? n1223 : n1224;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1226 = n1195[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:874:43 */
  assign n1228 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:874:64 */
  assign n1229 = ~auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:874:47 */
  assign n1230 = n1229 & n1228;
  /*# upstream/rtl/T80/T80.vhd:876:57 */
  assign n1231 = i_rld | i_rrd;
  /*# upstream/rtl/T80/T80.vhd:877:50 */
  assign n1232 = ~i_rxdd;
  /*# upstream/rtl/T80/T80.vhd:877:41 */
  assign n1233 = n1232 ? busb : n2343;
  /*# upstream/rtl/T80/T80.vhd:881:71 */
  assign n1234 = busa[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:882:71 */
  assign n1235 = busb[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:880:41 */
  assign n1236 = {n1235, n1234};
  /*# upstream/rtl/T80/T80.vhd:880:41 */
  assign n1237 = i_rld ? n1236 : n1233;
  /*# upstream/rtl/T80/T80.vhd:885:71 */
  assign n1238 = busb[7:4]; // extract
  /*# upstream/rtl/T80/T80.vhd:886:71 */
  assign n1239 = busa[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:884:41 */
  assign n1240 = {n1239, n1238};
  /*# upstream/rtl/T80/T80.vhd:884:41 */
  assign n1241 = i_rrd ? n1240 : n1237;
  /*# upstream/rtl/T80/T80.vhd:874:33 */
  assign n1242 = n1230 ? n1241 : n2343;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1243 = n1370 ? n1231 : i_rxdd;
  /*# upstream/rtl/T80/T80.vhd:893:41 */
  assign n1246 = {1'b1, 4'b0111};
  /*# upstream/rtl/T80/T80.vhd:205:16 */
  assign n1247 = {read_to_reg, set_busa_to};
  /*# upstream/rtl/T80/T80.vhd:893:41 */
  assign n1248 = read_to_acc ? n1246 : n1247;
  /*# upstream/rtl/T80/T80.vhd:890:33 */
  assign n1250 = t_res ? n1248 : 5'b00000;
  /*# upstream/rtl/T80/T80.vhd:899:43 */
  assign n1253 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:899:47 */
  assign n1254 = i_bt & n1253;
  /*# upstream/rtl/T80/T80.vhd:900:59 */
  assign n1255 = alu_q[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:901:59 */
  assign n1256 = alu_q[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:899:33 */
  assign n1259 = {n1256, 1'b0, n1255};
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1260 = n1225[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:899:33 */
  assign n1261 = n1254 ? 1'b0 : n1260;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1262 = n1225[4:2]; // extract
  /*# upstream/rtl/T80/T80.vhd:899:33 */
  assign n1263 = n1254 ? n1259 : n1262;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1265 = n1225[6:5]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1266 = n1225[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:905:43 */
  assign n1268 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:905:47 */
  assign n1269 = i_bc & n1268;
  /*# upstream/rtl/T80/T80.vhd:906:72 */
  assign n1270 = f_out[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:906:65 */
  assign n1272 = {7'b0000000, n1270};
  /*# upstream/rtl/T80/T80.vhd:906:52 */
  assign n1273 = alu_q - n1272;
  /*# upstream/rtl/T80/T80.vhd:907:55 */
  assign n1274 = n1273[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:908:55 */
  assign n1275 = n1273[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1276 = n1263[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:905:33 */
  assign n1277 = n1269 ? n1274 : n1276;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1278 = n1263[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:905:33 */
  assign n1279 = n1269 ? n1275 : n1278;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1281 = n1263[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:910:47 */
  assign n1283 = i_bc | i_bt;
  /*# upstream/rtl/T80/T80.vhd:910:33 */
  assign n1284 = n1283 ? incdecz : n1266;
  /*# upstream/rtl/T80/T80.vhd:914:44 */
  assign n1286 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:914:63 */
  assign n1287 = ~save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:914:48 */
  assign n1288 = n1287 & n1286;
  /*# upstream/rtl/T80/T80.vhd:914:86 */
  assign n1289 = ~auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:914:69 */
  assign n1290 = n1289 & n1288;
  /*# upstream/rtl/T80/T80.vhd:915:72 */
  assign n1292 = alu_op_r != 4'b0111;
  /*# upstream/rtl/T80/T80.vhd:915:59 */
  assign n1293 = n1292 & save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:914:93 */
  assign n1294 = n1290 | n1293;
  /*# upstream/rtl/T80/T80.vhd:917:41 */
  assign n1296 = read_to_reg_r == 5'b10111;
  /*# upstream/rtl/T80/T80.vhd:919:41 */
  assign n1298 = read_to_reg_r == 5'b10110;
  /*# upstream/rtl/T80/T80.vhd:921:41 */
  assign n1300 = read_to_reg_r == 5'b11000;
  /*# upstream/rtl/T80/T80.vhd:923:41 */
  assign n1302 = read_to_reg_r == 5'b11001;
  /*# upstream/rtl/T80/T80.vhd:925:41 */
  assign n1304 = read_to_reg_r == 5'b11011;
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  assign n1305 = {n1304, n1302, n1300, n1298, n1296};
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  always @*
    case (n1305)
      5'b10000: n1306 = n1242;
      5'b01000: n1306 = n1242;
      5'b00100: n1306 = n1242;
      5'b00010: n1306 = save_mux;
      5'b00001: n1306 = n1242;
      default: n1306 = n1242;
    endcase
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  always @*
    case (n1305)
      5'b10000: n1307 = n1165;
      5'b01000: n1307 = n1165;
      5'b00100: n1307 = n1165;
      5'b00010: n1307 = n1165;
      5'b00001: n1307 = save_mux;
      default: n1307 = n1165;
    endcase
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1308 = {n1265, n1279, n1281, n1277, n1284, n1261, n1226};
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  always @*
    case (n1305)
      5'b10000: n1309 = save_mux;
      5'b01000: n1309 = n1308;
      5'b00100: n1309 = n1308;
      5'b00010: n1309 = n1308;
      5'b00001: n1309 = n1308;
      default: n1309 = n1308;
    endcase
  /*# upstream/rtl/T80/T80.vhd:138:16 */
  assign n1310 = n1085[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  always @*
    case (n1305)
      5'b10000: n1311 = n1310;
      5'b01000: n1311 = n1310;
      5'b00100: n1311 = save_mux;
      5'b00010: n1311 = n1310;
      5'b00001: n1311 = n1310;
      default: n1311 = n1310;
    endcase
  /*# upstream/rtl/T80/T80.vhd:138:16 */
  assign n1312 = n1085[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:916:41 */
  always @*
    case (n1305)
      5'b10000: n1313 = n1312;
      5'b01000: n1313 = save_mux;
      5'b00100: n1313 = n1312;
      5'b00010: n1313 = n1312;
      5'b00001: n1313 = n1312;
      default: n1313 = n1312;
    endcase
  /*# upstream/rtl/T80/T80.vhd:934:41 */
  assign n1314 = xybit_undoc ? alu_q : n1306;
  /*# upstream/rtl/T80/T80.vhd:914:33 */
  assign n1315 = n1294 ? n1314 : n1242;
  /*# upstream/rtl/T80/T80.vhd:914:33 */
  assign n1316 = n1294 ? n1307 : n1165;
  /*# upstream/rtl/T80/T80.vhd:134:21 */
  assign n1317 = {n1265, n1279, n1281, n1277, n1284, n1261, n1226};
  /*# upstream/rtl/T80/T80.vhd:914:33 */
  assign n1318 = n1294 ? n1309 : n1317;
  /*# upstream/rtl/T80/T80.vhd:914:33 */
  assign n1319 = {n1313, n1311};
  /*# upstream/rtl/T80/T80.vhd:914:33 */
  assign n1320 = n1294 ? n1319 : n1085;
  /*# upstream/rtl/T80/T80.vhd:943:48 */
  assign n1322 = 1'b1 & t_res;
  /*# upstream/rtl/T80/T80.vhd:944:50 */
  assign n1323 = ~i_scf;
  /*# upstream/rtl/T80/T80.vhd:944:66 */
  assign n1324 = ~i_ccf;
  /*# upstream/rtl/T80/T80.vhd:944:56 */
  assign n1325 = n1324 & n1323;
  /*# upstream/rtl/T80/T80.vhd:945:54 */
  assign n1326 = f != f_last;
  /*# upstream/rtl/T80/T80.vhd:946:75 */
  assign n1327 = f[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:947:75 */
  assign n1328 = f[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:945:49 */
  assign n1331 = n1326 ? n1328 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:945:49 */
  assign n1332 = n1326 ? n1327 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:943:33 */
  assign n1333 = n1335 ? n1331 : n1101;
  /*# upstream/rtl/T80/T80.vhd:943:33 */
  assign n1334 = n1336 ? n1332 : n1103;
  /*# upstream/rtl/T80/T80.vhd:943:33 */
  assign n1335 = n1325 & n1322;
  /*# upstream/rtl/T80/T80.vhd:943:33 */
  assign n1336 = n1325 & n1322;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1337 = n1362 ? f : f_last;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1338 = clken ? n1074 : n2342;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1339 = clken ? n1315 : n2343;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1340 = clken ? n1316 : acc;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1341 = clken ? n1318 : f;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1342 = clken ? n1081 : ap;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1343 = clken ? n1082 : fp;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1344 = n1177 & clken;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1345 = clken ? n1180 : r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1346 = clken ? n1320 : sp;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1347 = clken ? n1086 : pc;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1348 = clken ? n1087 : alternate;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1349 = clken ? n1183 : wz;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1350 = clken ? n1093 : ir;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1351 = clken ? n1094 : iset;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1352 = n521 & clken;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1353 = n1095 & clken;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1354 = clken ? n1096 : xy_ind;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1355 = clken ? n1097 : btr_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1356 = clken ? n1098 : btr_r2;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1357 = clken ? n1099 : last_b;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1358 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1359 = clken ? n1333 : n1358;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1360 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1361 = clken ? n1334 : n1360;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1362 = n1322 & clken;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1363 = clken ? n1250 : read_to_reg_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1364 = clken ? arith16 : arith16_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1365 = clken ? n535 : z16_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1366 = clken ? n1105 : alu_op_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1367 = clken ? n1108 : save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1368 = clken ? preservec : preservec_r;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1369 = clken ? mcycles_d : mcycles;
  /*# upstream/rtl/T80/T80.vhd:452:25 */
  assign n1370 = n1230 & clken;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1376 = dirset ? n460 : n1338;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1377 = dirset ? n2343 : n1339;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1378 = dirset ? n452 : n1340;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1379 = dirset ? n453 : n1341;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1380 = dirset ? n454 : n1342;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1381 = dirset ? n455 : n1343;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1382 = dirset ? n456 : n1169;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1383 = dirset ? n457 : n1345;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1384 = dirset ? n458 : n1346;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1385 = dirset ? n459 : n1347;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1386 = dirset ? alternate : n1348;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1387 = dirset ? wz : n1349;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1388 = dirset ? ir : n1350;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1389 = dirset ? iset : n1351;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1390 = dirset ? n461 : n522;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1391 = dirset ? xy_state : n613;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1392 = dirset ? xy_ind : n1354;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1393 = dirset ? btr_r : n1355;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1394 = dirset ? btr_r2 : n1356;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1395 = dirset ? last_b : n1357;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1396 = q_reg[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1397 = dirset ? n1396 : n1359;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1398 = q_reg[5]; // extract
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1399 = dirset ? n1398 : n1361;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1400 = dirset ? f_last : n1337;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1401 = dirset ? read_to_reg_r : n1363;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1402 = dirset ? arith16_r : n1364;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1403 = dirset ? z16_r : n1365;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1404 = dirset ? alu_op_r : n1366;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1405 = dirset ? save_alu_r : n1367;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1406 = dirset ? preservec_r : n1368;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1407 = dirset ? mcycles : n1369;
  /*# upstream/rtl/T80/T80.vhd:440:25 */
  assign n1408 = dirset ? i_rxdd : n1243;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1492 = q_reg[2:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:400:17 */
  assign n1493 = n450 ? 3'b000 : n1492;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1497 = q_reg[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:400:17 */
  assign n1498 = n450 ? 1'b0 : n1497;
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n1502 = q_reg[7:6]; // extract
  /*# upstream/rtl/T80/T80.vhd:400:17 */
  assign n1503 = n450 ? 2'b00 : n1502;
  /*# upstream/rtl/T80/T80.vhd:967:102 */
  assign n1530 = mulu_prod32[3:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:967:81 */
  assign n1531 = {4'b0, mulu_fakt1};  // uext
  /*# upstream/rtl/T80/T80.vhd:967:81 */
  assign n1532 = {16'b0, n1530};  // uext
  /*# upstream/rtl/T80/T80.vhd:967:81 */
  assign n1533 = n1531 * n1532; // umul
  /*# upstream/rtl/T80/T80.vhd:967:144 */
  assign n1534 = mulu_prod32[31:16]; // extract
  /*# upstream/rtl/T80/T80.vhd:967:132 */
  assign n1536 = {4'b0000, n1534};
  /*# upstream/rtl/T80/T80.vhd:967:116 */
  assign n1537 = n1533 + n1536;
  /*# upstream/rtl/T80/T80.vhd:968:53 */
  assign n1538 = mulu_prod32[15:4]; // extract
  /*# upstream/rtl/T80/T80.vhd:978:63 */
  assign n1543 = set_busb_to[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:979:91 */
  assign n1544 = regbusb[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:981:91 */
  assign n1545 = regbusb[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:978:49 */
  assign n1546 = n1543 ? n1544 : n1545;
  /*# upstream/rtl/T80/T80.vhd:973:41 */
  assign n1548 = {16'b0000000000000000, regbusa};
  /*# upstream/rtl/T80/T80.vhd:973:41 */
  assign n1549 = {16'b0000000000000000, 8'bX, acc};
  /*# upstream/rtl/T80/T80.vhd:973:41 */
  assign n1550 = i_mulub ? n1549 : n1548;
  /*# upstream/rtl/T80/T80.vhd:973:41 */
  assign n1551 = {n1546, 8'b00000000};
  /*# upstream/rtl/T80/T80.vhd:973:41 */
  assign n1552 = i_mulub ? n1551 : regbusb;
  /*# upstream/rtl/T80/T80.vhd:972:33 */
  assign n1553 = t_res ? n1550 : mulu_tmp;
  /*# upstream/rtl/T80/T80.vhd:971:25 */
  assign n1556 = t_res & clken;
  /*# upstream/rtl/T80/T80.vhd:1005:70 */
  assign n1563 = set_busa_to[2:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1005:57 */
  assign n1564 = {alternate, n1563};
  /*# upstream/rtl/T80/T80.vhd:1006:43 */
  assign n1565 = ~xy_ind;
  /*# upstream/rtl/T80/T80.vhd:1006:62 */
  assign n1567 = xy_state != 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1006:49 */
  assign n1568 = n1567 & n1565;
  /*# upstream/rtl/T80/T80.vhd:1006:85 */
  assign n1569 = set_busa_to[2:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1006:98 */
  assign n1571 = n1569 == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:1006:70 */
  assign n1572 = n1571 & n1568;
  /*# upstream/rtl/T80/T80.vhd:1007:63 */
  assign n1573 = xy_state[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1007:67 */
  assign n1575 = {n1573, 2'b11};
  /*# upstream/rtl/T80/T80.vhd:1006:33 */
  assign n1576 = n1572 ? n1575 : n1564;
  /*# upstream/rtl/T80/T80.vhd:1011:70 */
  assign n1577 = set_busb_to[2:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1011:57 */
  assign n1578 = {alternate, n1577};
  /*# upstream/rtl/T80/T80.vhd:1012:43 */
  assign n1579 = ~xy_ind;
  /*# upstream/rtl/T80/T80.vhd:1012:62 */
  assign n1581 = xy_state != 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1012:49 */
  assign n1582 = n1581 & n1579;
  /*# upstream/rtl/T80/T80.vhd:1012:85 */
  assign n1583 = set_busb_to[2:1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1012:98 */
  assign n1585 = n1583 == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:1012:70 */
  assign n1586 = n1585 & n1582;
  /*# upstream/rtl/T80/T80.vhd:1013:63 */
  assign n1587 = xy_state[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1013:67 */
  assign n1589 = {n1587, 2'b11};
  /*# upstream/rtl/T80/T80.vhd:1012:33 */
  assign n1590 = n1586 ? n1589 : n1578;
  /*# upstream/rtl/T80/T80.vhd:1017:68 */
  assign n1591 = set_addr_to[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1017:55 */
  assign n1592 = {alternate, n1591};
  /*# upstream/rtl/T80/T80.vhd:1019:50 */
  assign n1593 = jumpxy | ldsphl;
  /*# upstream/rtl/T80/T80.vhd:1020:63 */
  assign n1595 = {alternate, 2'b10};
  /*# upstream/rtl/T80/T80.vhd:1019:33 */
  assign n1596 = n1593 ? n1595 : n1592;
  /*# upstream/rtl/T80/T80.vhd:1022:51 */
  assign n1597 = jumpxy | ldsphl;
  /*# upstream/rtl/T80/T80.vhd:1022:81 */
  assign n1599 = xy_state != 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1022:68 */
  assign n1600 = n1599 & n1597;
  /*# upstream/rtl/T80/T80.vhd:1022:101 */
  assign n1602 = mcycle == 3'b110;
  /*# upstream/rtl/T80/T80.vhd:1022:90 */
  assign n1603 = n1600 | n1602;
  /*# upstream/rtl/T80/T80.vhd:1023:61 */
  assign n1604 = xy_state[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1023:65 */
  assign n1606 = {n1604, 2'b11};
  /*# upstream/rtl/T80/T80.vhd:1022:33 */
  assign n1607 = n1603 ? n1606 : n1596;
  /*# upstream/rtl/T80/T80.vhd:1026:49 */
  assign n1608 = save_alu_r & i_djnz;
  /*# upstream/rtl/T80/T80.vhd:1026:70 */
  assign n1610 = 1'b1 & n1608;
  /*# upstream/rtl/T80/T80.vhd:1027:57 */
  assign n1611 = f_out[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:1026:33 */
  assign n1612 = n1610 ? n1611 : incdecz;
  /*# upstream/rtl/T80/T80.vhd:1029:44 */
  assign n1614 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1029:59 */
  assign n1616 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1029:74 */
  assign n1618 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1029:63 */
  assign n1619 = n1618 & n1616;
  /*# upstream/rtl/T80/T80.vhd:1029:48 */
  assign n1620 = n1614 | n1619;
  /*# upstream/rtl/T80/T80.vhd:1029:97 */
  assign n1621 = incdec_16[2:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1029:110 */
  assign n1623 = n1621 == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1029:84 */
  assign n1624 = n1623 & n1620;
  /*# upstream/rtl/T80/T80.vhd:1030:49 */
  assign n1626 = id16 == 16'b0000000000000000;
  /*# upstream/rtl/T80/T80.vhd:1030:41 */
  assign n1629 = n1626 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80.vhd:1029:33 */
  assign n1630 = n1624 ? n1629 : n1612;
  /*# upstream/rtl/T80/T80.vhd:1044:46 */
  assign n1642 = incdec_16[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1044:35 */
  assign n1643 = {alternate, n1642};
  /*# upstream/rtl/T80/T80.vhd:1044:72 */
  assign n1645 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1045:41 */
  assign n1647 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1045:56 */
  assign n1649 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1045:45 */
  assign n1650 = n1649 & n1647;
  /*# upstream/rtl/T80/T80.vhd:1045:77 */
  assign n1651 = incdec_16[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1045:64 */
  assign n1652 = n1651 & n1650;
  /*# upstream/rtl/T80/T80.vhd:1044:76 */
  assign n1653 = n1645 | n1652;
  /*# upstream/rtl/T80/T80.vhd:1045:102 */
  assign n1655 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1045:89 */
  assign n1656 = n1655 & n1653;
  /*# upstream/rtl/T80/T80.vhd:1044:59 */
  assign n1657 = n1656 ? n1643 : n1675;
  /*# upstream/rtl/T80/T80.vhd:1046:33 */
  assign n1658 = xy_state[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1046:37 */
  assign n1660 = {n1658, 2'b11};
  /*# upstream/rtl/T80/T80.vhd:1046:57 */
  assign n1662 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1047:41 */
  assign n1664 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1047:56 */
  assign n1666 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1047:45 */
  assign n1667 = n1666 & n1664;
  /*# upstream/rtl/T80/T80.vhd:1047:77 */
  assign n1668 = incdec_16[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1047:64 */
  assign n1669 = n1668 & n1667;
  /*# upstream/rtl/T80/T80.vhd:1046:61 */
  assign n1670 = n1662 | n1669;
  /*# upstream/rtl/T80/T80.vhd:1047:102 */
  assign n1671 = incdec_16[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1047:115 */
  assign n1673 = n1671 == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:1047:89 */
  assign n1674 = n1673 & n1670;
  /*# upstream/rtl/T80/T80.vhd:1045:109 */
  assign n1675 = n1674 ? n1660 : n1681;
  /*# upstream/rtl/T80/T80.vhd:1049:35 */
  assign n1677 = {alternate, 2'b10};
  /*# upstream/rtl/T80/T80.vhd:1049:75 */
  assign n1679 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1049:64 */
  assign n1680 = n1679 & exchangedh;
  /*# upstream/rtl/T80/T80.vhd:1047:122 */
  assign n1681 = n1680 ? n1677 : n1688;
  /*# upstream/rtl/T80/T80.vhd:1050:35 */
  assign n1683 = {alternate, 2'b01};
  /*# upstream/rtl/T80/T80.vhd:1050:65 */
  assign n1684 = exchangedh | i_mulu;
  /*# upstream/rtl/T80/T80.vhd:1050:93 */
  assign n1686 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1050:82 */
  assign n1687 = n1686 & n1684;
  /*# upstream/rtl/T80/T80.vhd:1049:79 */
  assign n1688 = n1687 ? n1683 : n1697;
  /*# upstream/rtl/T80/T80.vhd:1052:35 */
  assign n1690 = {alternate, 2'b10};
  /*# upstream/rtl/T80/T80.vhd:1052:77 */
  assign n1692 = xy_state == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1052:64 */
  assign n1693 = n1692 & exchangewh;
  /*# upstream/rtl/T80/T80.vhd:1052:95 */
  assign n1695 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1052:84 */
  assign n1696 = n1695 & n1693;
  /*# upstream/rtl/T80/T80.vhd:1050:97 */
  assign n1697 = n1696 ? n1690 : n1704;
  /*# upstream/rtl/T80/T80.vhd:1053:33 */
  assign n1698 = xy_state[1]; // extract
  /*# upstream/rtl/T80/T80.vhd:1053:37 */
  assign n1700 = {n1698, 2'b11};
  /*# upstream/rtl/T80/T80.vhd:1053:77 */
  assign n1702 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1053:66 */
  assign n1703 = n1702 & exchangewh;
  /*# upstream/rtl/T80/T80.vhd:1052:99 */
  assign n1704 = n1703 ? n1700 : n1709;
  /*# upstream/rtl/T80/T80.vhd:1055:60 */
  assign n1707 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1055:49 */
  assign n1708 = n1707 & ldhlsp;
  /*# upstream/rtl/T80/T80.vhd:1053:81 */
  assign n1709 = n1708 ? 3'b010 : regaddra_r;
  /*# upstream/rtl/T80/T80.vhd:1062:35 */
  assign n1711 = {alternate, 2'b01};
  /*# upstream/rtl/T80/T80.vhd:1062:75 */
  assign n1713 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1062:64 */
  assign n1714 = n1713 & exchangedh;
  /*# upstream/rtl/T80/T80.vhd:1062:42 */
  assign n1715 = n1714 ? n1711 : regaddrb_r;
  /*# upstream/rtl/T80/T80.vhd:1066:33 */
  assign n1717 = regbusa - 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:1066:51 */
  assign n1718 = incdec_16[3]; // extract
  /*# upstream/rtl/T80/T80.vhd:1066:37 */
  assign n1719 = n1718 ? n1717 : n1721;
  /*# upstream/rtl/T80/T80.vhd:1067:41 */
  assign n1721 = regbusa + 16'b0000000000000001;
  /*# upstream/rtl/T80/T80.vhd:1074:28 */
  assign n1725 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1074:47 */
  assign n1726 = ~save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:1074:32 */
  assign n1727 = n1726 & n1725;
  /*# upstream/rtl/T80/T80.vhd:1074:70 */
  assign n1728 = ~auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:1074:53 */
  assign n1729 = n1728 & n1727;
  /*# upstream/rtl/T80/T80.vhd:1075:56 */
  assign n1731 = alu_op_r != 4'b0111;
  /*# upstream/rtl/T80/T80.vhd:1075:43 */
  assign n1732 = n1731 & save_alu_r;
  /*# upstream/rtl/T80/T80.vhd:1074:77 */
  assign n1733 = n1729 | n1732;
  /*# upstream/rtl/T80/T80.vhd:1078:60 */
  assign n1734 = read_to_reg_r[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1078:43 */
  assign n1735 = ~n1734;
  /*# upstream/rtl/T80/T80.vhd:1079:56 */
  assign n1736 = read_to_reg_r[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1077:25 */
  assign n1738 = read_to_reg_r == 5'b10000;
  /*# upstream/rtl/T80/T80.vhd:1077:38 */
  assign n1740 = read_to_reg_r == 5'b10001;
  /*# upstream/rtl/T80/T80.vhd:1077:38 */
  assign n1741 = n1738 | n1740;
  /*# upstream/rtl/T80/T80.vhd:1077:48 */
  assign n1743 = read_to_reg_r == 5'b10010;
  /*# upstream/rtl/T80/T80.vhd:1077:48 */
  assign n1744 = n1741 | n1743;
  /*# upstream/rtl/T80/T80.vhd:1077:58 */
  assign n1746 = read_to_reg_r == 5'b10011;
  /*# upstream/rtl/T80/T80.vhd:1077:58 */
  assign n1747 = n1744 | n1746;
  /*# upstream/rtl/T80/T80.vhd:1077:68 */
  assign n1749 = read_to_reg_r == 5'b10100;
  /*# upstream/rtl/T80/T80.vhd:1077:68 */
  assign n1750 = n1747 | n1749;
  /*# upstream/rtl/T80/T80.vhd:1077:78 */
  assign n1752 = read_to_reg_r == 5'b10101;
  /*# upstream/rtl/T80/T80.vhd:1077:78 */
  assign n1753 = n1750 | n1752;
  /*# upstream/rtl/T80/T80.vhd:1076:25 */
  always @*
    case (n1753)
      1'b1: n1755 = n1735;
      default: n1755 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1076:25 */
  always @*
    case (n1753)
      1'b1: n1757 = n1736;
      default: n1757 = 1'b0;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1074:17 */
  assign n1759 = n1733 ? n1755 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1074:17 */
  assign n1762 = n1733 ? n1757 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1084:60 */
  assign n1765 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1084:50 */
  assign n1766 = t_res | n1765;
  /*# upstream/rtl/T80/T80.vhd:1084:33 */
  assign n1767 = n1766 & i_mulu;
  /*# upstream/rtl/T80/T80.vhd:1084:17 */
  assign n1769 = n1767 ? 1'b1 : n1759;
  /*# upstream/rtl/T80/T80.vhd:1084:17 */
  assign n1771 = n1767 ? 1'b1 : n1762;
  /*# upstream/rtl/T80/T80.vhd:1089:49 */
  assign n1773 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1089:63 */
  assign n1775 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1089:53 */
  assign n1776 = n1773 | n1775;
  /*# upstream/rtl/T80/T80.vhd:1089:37 */
  assign n1777 = n1776 & exchangedh;
  /*# upstream/rtl/T80/T80.vhd:1089:17 */
  assign n1779 = n1777 ? 1'b1 : n1769;
  /*# upstream/rtl/T80/T80.vhd:1089:17 */
  assign n1781 = n1777 ? 1'b1 : n1771;
  /*# upstream/rtl/T80/T80.vhd:1094:46 */
  assign n1783 = mcycle == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1094:35 */
  assign n1784 = n1783 & ldhlsp;
  /*# upstream/rtl/T80/T80.vhd:1094:55 */
  assign n1785 = n1784 | exchangewh;
  /*# upstream/rtl/T80/T80.vhd:1094:87 */
  assign n1787 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1094:76 */
  assign n1788 = n1787 & n1785;
  /*# upstream/rtl/T80/T80.vhd:1094:17 */
  assign n1790 = n1788 ? 1'b1 : n1779;
  /*# upstream/rtl/T80/T80.vhd:1094:17 */
  assign n1792 = n1788 ? 1'b1 : n1781;
  /*# upstream/rtl/T80/T80.vhd:1099:29 */
  assign n1793 = incdec_16[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1099:52 */
  assign n1795 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1099:56 */
  assign n1796 = wait_n & n1795;
  /*# upstream/rtl/T80/T80.vhd:1099:84 */
  assign n1798 = mcycle != 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1099:73 */
  assign n1799 = n1798 & n1796;
  /*# upstream/rtl/T80/T80.vhd:1099:105 */
  assign n1801 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1099:120 */
  assign n1803 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1099:109 */
  assign n1804 = n1803 & n1801;
  /*# upstream/rtl/T80/T80.vhd:1099:94 */
  assign n1805 = n1799 | n1804;
  /*# upstream/rtl/T80/T80.vhd:1099:39 */
  assign n1806 = n1805 & n1793;
  /*# upstream/rtl/T80/T80.vhd:1100:39 */
  assign n1807 = incdec_16[1:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1101:25 */
  assign n1809 = n1807 == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1101:35 */
  assign n1811 = n1807 == 2'b01;
  /*# upstream/rtl/T80/T80.vhd:1101:35 */
  assign n1812 = n1809 | n1811;
  /*# upstream/rtl/T80/T80.vhd:1101:42 */
  assign n1814 = n1807 == 2'b10;
  /*# upstream/rtl/T80/T80.vhd:1101:42 */
  assign n1815 = n1812 | n1814;
  /*# upstream/rtl/T80/T80.vhd:1100:25 */
  always @*
    case (n1815)
      1'b1: n1817 = 1'b1;
      default: n1817 = n1790;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1100:25 */
  always @*
    case (n1815)
      1'b1: n1819 = 1'b1;
      default: n1819 = n1792;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1099:17 */
  assign n1820 = n1806 ? n1817 : n1790;
  /*# upstream/rtl/T80/T80.vhd:1099:17 */
  assign n1821 = n1806 ? n1819 : n1792;
  /*# upstream/rtl/T80/T80.vhd:1109:58 */
  assign n1823 = {{8{save_mux[7]}}, save_mux}; // sext
  /*# upstream/rtl/T80/T80.vhd:1109:58 */
  assign n1824 = sp + n1823;
  /*# upstream/rtl/T80/T80.vhd:1119:54 */
  assign n1827 = mulu_prod32[31:24]; // extract
  /*# upstream/rtl/T80/T80.vhd:1120:54 */
  assign n1828 = mulu_prod32[23:16]; // extract
  /*# upstream/rtl/T80/T80.vhd:1122:51 */
  assign n1829 = mulu_tmp[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1123:51 */
  assign n1830 = mulu_tmp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1118:25 */
  assign n1831 = t_res ? n1827 : n1829;
  /*# upstream/rtl/T80/T80.vhd:1118:25 */
  assign n1832 = t_res ? n1828 : n1830;
  /*# upstream/rtl/T80/T80.vhd:1117:17 */
  assign n1833 = i_mulu ? n1831 : save_mux;
  /*# upstream/rtl/T80/T80.vhd:1117:17 */
  assign n1834 = i_mulu ? n1832 : save_mux;
  /*# upstream/rtl/T80/T80.vhd:1127:44 */
  assign n1836 = mcycle == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1127:33 */
  assign n1837 = n1836 & ldhlsp;
  /*# upstream/rtl/T80/T80.vhd:1127:63 */
  assign n1839 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1127:52 */
  assign n1840 = n1839 & n1837;
  /*# upstream/rtl/T80/T80.vhd:1128:43 */
  assign n1841 = tmpaddr2[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1129:43 */
  assign n1842 = tmpaddr2[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1127:17 */
  assign n1843 = n1840 ? n1841 : n1833;
  /*# upstream/rtl/T80/T80.vhd:1127:17 */
  assign n1844 = n1840 ? n1842 : n1834;
  /*# upstream/rtl/T80/T80.vhd:1132:48 */
  assign n1846 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1132:37 */
  assign n1847 = n1846 & exchangedh;
  /*# upstream/rtl/T80/T80.vhd:1133:42 */
  assign n1848 = regbusb[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1134:42 */
  assign n1849 = regbusb[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1132:17 */
  assign n1850 = n1847 ? n1848 : n1843;
  /*# upstream/rtl/T80/T80.vhd:1132:17 */
  assign n1851 = n1847 ? n1849 : n1844;
  /*# upstream/rtl/T80/T80.vhd:1136:48 */
  assign n1853 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1136:37 */
  assign n1854 = n1853 & exchangedh;
  /*# upstream/rtl/T80/T80.vhd:1137:44 */
  assign n1855 = regbusa_r[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1138:44 */
  assign n1856 = regbusa_r[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1136:17 */
  assign n1857 = n1854 ? n1855 : n1850;
  /*# upstream/rtl/T80/T80.vhd:1136:17 */
  assign n1858 = n1854 ? n1856 : n1851;
  /*# upstream/rtl/T80/T80.vhd:1140:48 */
  assign n1860 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80.vhd:1140:37 */
  assign n1861 = n1860 & exchangewh;
  /*# upstream/rtl/T80/T80.vhd:1141:37 */
  assign n1862 = wz[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1142:37 */
  assign n1863 = wz[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1140:17 */
  assign n1864 = n1861 ? n1862 : n1857;
  /*# upstream/rtl/T80/T80.vhd:1140:17 */
  assign n1865 = n1861 ? n1863 : n1858;
  /*# upstream/rtl/T80/T80.vhd:1144:29 */
  assign n1866 = incdec_16[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1144:52 */
  assign n1868 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1144:67 */
  assign n1870 = mcycle != 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1144:56 */
  assign n1871 = n1870 & n1868;
  /*# upstream/rtl/T80/T80.vhd:1144:88 */
  assign n1873 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1144:103 */
  assign n1875 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1144:92 */
  assign n1876 = n1875 & n1873;
  /*# upstream/rtl/T80/T80.vhd:1144:77 */
  assign n1877 = n1871 | n1876;
  /*# upstream/rtl/T80/T80.vhd:1144:39 */
  assign n1878 = n1877 & n1866;
  /*# upstream/rtl/T80/T80.vhd:1145:56 */
  assign n1879 = id16[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1146:56 */
  assign n1880 = id16[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1144:17 */
  assign n1881 = n1878 ? n1879 : n1864;
  /*# upstream/rtl/T80/T80.vhd:1144:17 */
  assign n1882 = n1878 ? n1880 : n1865;
  /*# upstream/rtl/T80/T80.vhd:1169:36 */
  assign n1891 = dir[207:80]; // extract
  /*# upstream/rtl/T80/T80.vhd:1150:9 */
  t80_reg_Brtl regs (
    .clk(clk_n),
    .cen(clken),
    .weh(regweh),
    .wel(regwel),
    .addra(regaddra),
    .addrb(regaddrb),
    .addrc(regaddrc),
    .dih(regdih),
    .dil(regdil),
    .dirset(dirset),
    .dir(n1891),
    .doah(regs_n1884),
    .doal(regs_n1885),
    .dobh(regs_n1886),
    .dobl(regs_n1887),
    .doch(regs_n1888),
    .docl(regs_n1889),
    .dor(regs_n1890));
  /*# upstream/rtl/T80/T80.vhd:1181:33 */
  assign n1910 = set_busb_to == 4'b0111;
  /*# upstream/rtl/T80/T80.vhd:1184:55 */
  assign n1911 = set_busb_to[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1185:64 */
  assign n1912 = regbusb[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1187:64 */
  assign n1913 = regbusb[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1184:41 */
  assign n1914 = n1911 ? n1912 : n1913;
  /*# upstream/rtl/T80/T80.vhd:1183:33 */
  assign n1916 = set_busb_to == 4'b0000;
  /*# upstream/rtl/T80/T80.vhd:1183:45 */
  assign n1918 = set_busb_to == 4'b0001;
  /*# upstream/rtl/T80/T80.vhd:1183:45 */
  assign n1919 = n1916 | n1918;
  /*# upstream/rtl/T80/T80.vhd:1183:54 */
  assign n1921 = set_busb_to == 4'b0010;
  /*# upstream/rtl/T80/T80.vhd:1183:54 */
  assign n1922 = n1919 | n1921;
  /*# upstream/rtl/T80/T80.vhd:1183:63 */
  assign n1924 = set_busb_to == 4'b0011;
  /*# upstream/rtl/T80/T80.vhd:1183:63 */
  assign n1925 = n1922 | n1924;
  /*# upstream/rtl/T80/T80.vhd:1183:72 */
  assign n1927 = set_busb_to == 4'b0100;
  /*# upstream/rtl/T80/T80.vhd:1183:72 */
  assign n1928 = n1925 | n1927;
  /*# upstream/rtl/T80/T80.vhd:1183:81 */
  assign n1930 = set_busb_to == 4'b0101;
  /*# upstream/rtl/T80/T80.vhd:1183:81 */
  assign n1931 = n1928 | n1930;
  /*# upstream/rtl/T80/T80.vhd:1189:33 */
  assign n1933 = set_busb_to == 4'b0110;
  /*# upstream/rtl/T80/T80.vhd:1192:68 */
  assign n1934 = sp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1191:33 */
  assign n1936 = set_busb_to == 4'b1000;
  /*# upstream/rtl/T80/T80.vhd:1194:68 */
  assign n1937 = sp[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1193:33 */
  assign n1939 = set_busb_to == 4'b1001;
  /*# upstream/rtl/T80/T80.vhd:1195:33 */
  assign n1941 = set_busb_to == 4'b1010;
  /*# upstream/rtl/T80/T80.vhd:1197:33 */
  assign n1943 = set_busb_to == 4'b1011;
  /*# upstream/rtl/T80/T80.vhd:1200:68 */
  assign n1944 = pc[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1199:33 */
  assign n1946 = set_busb_to == 4'b1100;
  /*# upstream/rtl/T80/T80.vhd:1202:68 */
  assign n1947 = pc[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1201:33 */
  assign n1949 = set_busb_to == 4'b1101;
  /*# upstream/rtl/T80/T80.vhd:1204:47 */
  assign n1951 = ir == 8'b01110001;
  /*# upstream/rtl/T80/T80.vhd:1204:55 */
  assign n1952 = out0 & n1951;
  /*# upstream/rtl/T80/T80.vhd:1204:41 */
  assign n1955 = n1952 ? 8'b11111111 : 8'b00000000;
  /*# upstream/rtl/T80/T80.vhd:1203:33 */
  assign n1957 = set_busb_to == 4'b1110;
  /*# upstream/rtl/T80/T80.vhd:1180:33 */
  assign n1958 = {n1957, n1949, n1946, n1943, n1941, n1939, n1936, n1933, n1931, n1910};
  /*# upstream/rtl/T80/T80.vhd:1180:33 */
  always @*
    case (n1958)
      10'b1000000000: n1961 = n1955;
      10'b0100000000: n1961 = n1947;
      10'b0010000000: n1961 = n1944;
      10'b0001000000: n1961 = f;
      10'b0000100000: n1961 = 8'b00000001;
      10'b0000010000: n1961 = n1937;
      10'b0000001000: n1961 = n1934;
      10'b0000000100: n1961 = di_reg;
      10'b0000000010: n1961 = n1914;
      10'b0000000001: n1961 = acc;
      default: n1961 = 8'bX;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1214:33 */
  assign n1963 = set_busa_to == 4'b0111;
  /*# upstream/rtl/T80/T80.vhd:1217:55 */
  assign n1964 = set_busa_to[0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1218:64 */
  assign n1965 = regbusa[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1220:64 */
  assign n1966 = regbusa[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1217:41 */
  assign n1967 = n1964 ? n1965 : n1966;
  /*# upstream/rtl/T80/T80.vhd:1216:33 */
  assign n1969 = set_busa_to == 4'b0000;
  /*# upstream/rtl/T80/T80.vhd:1216:45 */
  assign n1971 = set_busa_to == 4'b0001;
  /*# upstream/rtl/T80/T80.vhd:1216:45 */
  assign n1972 = n1969 | n1971;
  /*# upstream/rtl/T80/T80.vhd:1216:54 */
  assign n1974 = set_busa_to == 4'b0010;
  /*# upstream/rtl/T80/T80.vhd:1216:54 */
  assign n1975 = n1972 | n1974;
  /*# upstream/rtl/T80/T80.vhd:1216:63 */
  assign n1977 = set_busa_to == 4'b0011;
  /*# upstream/rtl/T80/T80.vhd:1216:63 */
  assign n1978 = n1975 | n1977;
  /*# upstream/rtl/T80/T80.vhd:1216:72 */
  assign n1980 = set_busa_to == 4'b0100;
  /*# upstream/rtl/T80/T80.vhd:1216:72 */
  assign n1981 = n1978 | n1980;
  /*# upstream/rtl/T80/T80.vhd:1216:81 */
  assign n1983 = set_busa_to == 4'b0101;
  /*# upstream/rtl/T80/T80.vhd:1216:81 */
  assign n1984 = n1981 | n1983;
  /*# upstream/rtl/T80/T80.vhd:1222:33 */
  assign n1986 = set_busa_to == 4'b0110;
  /*# upstream/rtl/T80/T80.vhd:1225:68 */
  assign n1987 = sp[7:0]; // extract
  /*# upstream/rtl/T80/T80.vhd:1224:33 */
  assign n1989 = set_busa_to == 4'b1000;
  /*# upstream/rtl/T80/T80.vhd:1227:68 */
  assign n1990 = sp[15:8]; // extract
  /*# upstream/rtl/T80/T80.vhd:1226:33 */
  assign n1992 = set_busa_to == 4'b1001;
  /*# upstream/rtl/T80/T80.vhd:1228:33 */
  assign n1994 = set_busa_to == 4'b1010;
  /*# upstream/rtl/T80/T80.vhd:1213:33 */
  assign n1995 = {n1994, n1992, n1989, n1986, n1984, n1963};
  /*# upstream/rtl/T80/T80.vhd:1213:33 */
  always @*
    case (n1995)
      6'b100000: n1998 = 8'b00000000;
      6'b010000: n1998 = n1990;
      6'b001000: n1998 = n1987;
      6'b000100: n1998 = di_reg;
      6'b000010: n1998 = n1967;
      6'b000001: n1998 = acc;
      default: n1998 = 8'bX;
    endcase
  /*# upstream/rtl/T80/T80.vhd:1233:33 */
  assign n1999 = xybit_undoc ? di_reg : n1961;
  /*# upstream/rtl/T80/T80.vhd:1233:33 */
  assign n2000 = xybit_undoc ? di_reg : n1998;
  /*# upstream/rtl/T80/T80.vhd:1248:28 */
  assign n2008 = ~reset_n;
  /*# upstream/rtl/T80/T80.vhd:1251:35 */
  assign n2010 = ~dirset;
  /*# upstream/rtl/T80/T80.vhd:1251:41 */
  assign n2011 = cen & n2010;
  /*# upstream/rtl/T80/T80.vhd:1252:43 */
  assign n2013 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1252:64 */
  assign n2015 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1252:69 */
  assign n2016 = wait_n & n2015;
  /*# upstream/rtl/T80/T80.vhd:1252:97 */
  assign n2018 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1252:87 */
  assign n2019 = n2016 | n2018;
  /*# upstream/rtl/T80/T80.vhd:1252:51 */
  assign n2020 = n2019 & n2013;
  /*# upstream/rtl/T80/T80.vhd:1252:33 */
  assign n2023 = n2020 ? 1'b0 : 1'b1;
  /*# upstream/rtl/T80/T80.vhd:1264:19 */
  assign n2029 = ~halt_ff;
  /*# upstream/rtl/T80/T80.vhd:1265:32 */
  assign n2030 = busack & reset_n;
  /*# upstream/rtl/T80/T80.vhd:1265:20 */
  assign n2031 = ~n2030;
  /*# upstream/rtl/T80/T80.vhd:1266:23 */
  assign n2032 = ~intcycle;
  /*# upstream/rtl/T80/T80.vhd:1276:26 */
  always @*
    n2033_oldnmi_n = n2413; // (isignal)
  initial
    n2033_oldnmi_n = 1'bX;
  /*# upstream/rtl/T80/T80.vhd:1278:28 */
  assign n2036 = ~reset_n;
  /*# upstream/rtl/T80/T80.vhd:1296:48 */
  assign n2038 = dir[211]; // extract
  /*# upstream/rtl/T80/T80.vhd:1297:48 */
  assign n2039 = dir[210]; // extract
  /*# upstream/rtl/T80/T80.vhd:1299:42 */
  assign n2040 = ~nmi_n;
  /*# upstream/rtl/T80/T80.vhd:1299:48 */
  assign n2041 = n2033_oldnmi_n & n2040;
  /*# upstream/rtl/T80/T80.vhd:1299:33 */
  assign n2043 = n2041 ? 1'b1 : nmi_s;
  /*# upstream/rtl/T80/T80.vhd:1305:53 */
  assign n2044 = ~busrq_n;
  /*# upstream/rtl/T80/T80.vhd:1311:75 */
  assign n2045 = auto_wait | iorq_i;
  /*# upstream/rtl/T80/T80.vhd:1307:41 */
  assign n2047 = t_res ? 1'b0 : n2045;
  /*# upstream/rtl/T80/T80.vhd:1307:41 */
  assign n2049 = t_res ? 1'b0 : auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:1313:68 */
  assign n2050 = ir[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:1313:62 */
  assign n2051 = ~n2050;
  /*# upstream/rtl/T80/T80.vhd:1313:80 */
  assign n2052 = f[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1313:75 */
  assign n2053 = ~n2052;
  /*# upstream/rtl/T80/T80.vhd:1313:72 */
  assign n2054 = n2051 | n2053;
  /*# upstream/rtl/T80/T80.vhd:1313:57 */
  assign n2055 = i_bt & n2054;
  /*# upstream/rtl/T80/T80.vhd:1314:74 */
  assign n2056 = ir[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:1314:68 */
  assign n2057 = ~n2056;
  /*# upstream/rtl/T80/T80.vhd:1314:82 */
  assign n2058 = f[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:1314:78 */
  assign n2059 = n2057 | n2058;
  /*# upstream/rtl/T80/T80.vhd:1314:99 */
  assign n2060 = f[2]; // extract
  /*# upstream/rtl/T80/T80.vhd:1314:94 */
  assign n2061 = ~n2060;
  /*# upstream/rtl/T80/T80.vhd:1314:91 */
  assign n2062 = n2059 | n2061;
  /*# upstream/rtl/T80/T80.vhd:1314:63 */
  assign n2063 = i_bc & n2062;
  /*# upstream/rtl/T80/T80.vhd:1313:91 */
  assign n2064 = n2055 | n2063;
  /*# upstream/rtl/T80/T80.vhd:1315:75 */
  assign n2065 = ir[4]; // extract
  /*# upstream/rtl/T80/T80.vhd:1315:69 */
  assign n2066 = ~n2065;
  /*# upstream/rtl/T80/T80.vhd:1315:83 */
  assign n2067 = f[6]; // extract
  /*# upstream/rtl/T80/T80.vhd:1315:79 */
  assign n2068 = n2066 | n2067;
  /*# upstream/rtl/T80/T80.vhd:1315:64 */
  assign n2069 = i_btr & n2068;
  /*# upstream/rtl/T80/T80.vhd:1314:110 */
  assign n2070 = n2064 | n2069;
  /*# upstream/rtl/T80/T80.vhd:1316:51 */
  assign n2072 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1317:49 */
  assign n2074 = setei ? 1'b1 : inte_ff1;
  /*# upstream/rtl/T80/T80.vhd:1316:41 */
  assign n2076 = n2079 ? 1'b1 : inte_ff2;
  /*# upstream/rtl/T80/T80.vhd:1321:49 */
  assign n2077 = i_retn ? inte_ff2 : n2074;
  /*# upstream/rtl/T80/T80.vhd:1316:41 */
  assign n2078 = n2072 ? n2077 : inte_ff1;
  /*# upstream/rtl/T80/T80.vhd:1316:41 */
  assign n2079 = setei & n2072;
  /*# upstream/rtl/T80/T80.vhd:1325:51 */
  assign n2081 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80.vhd:1325:41 */
  assign n2083 = n2086 ? 1'b0 : n2078;
  /*# upstream/rtl/T80/T80.vhd:1325:41 */
  assign n2085 = n2087 ? 1'b0 : n2076;
  /*# upstream/rtl/T80/T80.vhd:1325:41 */
  assign n2086 = setdi & n2081;
  /*# upstream/rtl/T80/T80.vhd:1325:41 */
  assign n2087 = setdi & n2081;
  /*# upstream/rtl/T80/T80.vhd:1331:59 */
  assign n2088 = intcycle | nmicycle;
  /*# upstream/rtl/T80/T80.vhd:1331:41 */
  assign n2090 = n2088 ? 1'b0 : halt_ff;
  /*# upstream/rtl/T80/T80.vhd:1334:51 */
  assign n2092 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1334:70 */
  assign n2094 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1334:59 */
  assign n2095 = n2094 & n2092;
  /*# upstream/rtl/T80/T80.vhd:1334:74 */
  assign n2096 = wait_n & n2095;
  /*# upstream/rtl/T80/T80.vhd:1334:41 */
  assign n2098 = n2096 ? 1'b1 : n2339;
  /*# upstream/rtl/T80/T80.vhd:1337:59 */
  assign n2099 = busack & busreq_s;
  /*# upstream/rtl/T80/T80.vhd:1340:59 */
  assign n2101 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1340:74 */
  assign n2102 = ~wait_n;
  /*# upstream/rtl/T80/T80.vhd:1340:63 */
  assign n2103 = n2102 & n2101;
  /*# upstream/rtl/T80/T80.vhd:1342:71 */
  assign n2105 = 1'b1 & halt;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2107 = n2216 ? 1'b1 : n2090;
  /*# upstream/rtl/T80/T80.vhd:1359:79 */
  assign n2109 = ir == 8'b00110110;
  /*# upstream/rtl/T80/T80.vhd:1359:92 */
  assign n2111 = 1'b1 & n2109;
  /*# upstream/rtl/T80/T80.vhd:1359:73 */
  assign n2113 = n2111 ? 3'b010 : mcycle;
  /*# upstream/rtl/T80/T80.vhd:1362:79 */
  assign n2115 = mcycle == 3'b111;
  /*# upstream/rtl/T80/T80.vhd:1362:88 */
  assign n2119 = n2115 | 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1363:121 */
  assign n2121 = pre_xy_f_m + 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1364:79 */
  assign n2122 = mcycle == mcycles;
  /*# upstream/rtl/T80/T80.vhd:1364:90 */
  assign n2123 = n2122 | no_btr;
  /*# upstream/rtl/T80/T80.vhd:1364:117 */
  assign n2125 = mcycle == 3'b010;
  /*# upstream/rtl/T80/T80.vhd:1364:125 */
  assign n2126 = i_djnz & n2125;
  /*# upstream/rtl/T80/T80.vhd:1364:142 */
  assign n2127 = incdecz & n2126;
  /*# upstream/rtl/T80/T80.vhd:1364:106 */
  assign n2128 = n2123 | n2127;
  /*# upstream/rtl/T80/T80.vhd:1369:99 */
  assign n2130 = prefix == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1369:88 */
  assign n2131 = n2130 & nmi_s;
  /*# upstream/rtl/T80/T80.vhd:1373:103 */
  assign n2132 = ~int_n;
  /*# upstream/rtl/T80/T80.vhd:1373:94 */
  assign n2133 = n2132 & inte_ff1;
  /*# upstream/rtl/T80/T80.vhd:1373:119 */
  assign n2135 = prefix == 2'b00;
  /*# upstream/rtl/T80/T80.vhd:1373:108 */
  assign n2136 = n2135 & n2133;
  /*# upstream/rtl/T80/T80.vhd:1373:136 */
  assign n2137 = ~setei;
  /*# upstream/rtl/T80/T80.vhd:1373:126 */
  assign n2138 = n2137 & n2136;
  /*# upstream/rtl/T80/T80.vhd:1373:73 */
  assign n2142 = n2138 ? 1'b0 : n2083;
  /*# upstream/rtl/T80/T80.vhd:1373:73 */
  assign n2144 = n2138 ? 1'b0 : n2085;
  /*# upstream/rtl/T80/T80.vhd:1373:73 */
  assign n2147 = n2138 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1369:73 */
  assign n2149 = n2131 ? 1'b0 : n2142;
  /*# upstream/rtl/T80/T80.vhd:1369:73 */
  assign n2150 = n2131 ? n2085 : n2144;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2152 = n2168 ? 1'b0 : n2043;
  /*# upstream/rtl/T80/T80.vhd:1369:73 */
  assign n2154 = n2131 ? 1'b0 : n2147;
  /*# upstream/rtl/T80/T80.vhd:1369:73 */
  assign n2158 = n2131 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1381:117 */
  assign n2161 = mcycle + 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2163 = n2128 ? 1'b0 : n2098;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2165 = n2128 ? 3'b001 : n2161;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2166 = n2128 ? n2149 : n2083;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2167 = n2128 ? n2150 : n2085;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2168 = n2131 & n2128;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2169 = n2128 ? n2154 : intcycle;
  /*# upstream/rtl/T80/T80.vhd:1364:65 */
  assign n2170 = n2128 ? n2158 : nmicycle;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2171 = n2119 ? n2098 : n2163;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2172 = n2119 ? n2121 : n2165;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2173 = n2119 ? n2083 : n2166;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2174 = n2119 ? n2085 : n2167;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2175 = n2119 ? n2043 : n2152;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2176 = n2119 ? intcycle : n2169;
  /*# upstream/rtl/T80/T80.vhd:1362:65 */
  assign n2177 = n2119 ? nmicycle : n2170;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2178 = nextis_xy_fetch ? n2098 : n2171;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2180 = nextis_xy_fetch ? 3'b110 : n2172;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2181 = nextis_xy_fetch ? n2083 : n2173;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2182 = nextis_xy_fetch ? n2085 : n2174;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2183 = nextis_xy_fetch ? n2043 : n2175;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2184 = nextis_xy_fetch ? n2113 : pre_xy_f_m;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2185 = nextis_xy_fetch ? intcycle : n2176;
  /*# upstream/rtl/T80/T80.vhd:1356:65 */
  assign n2186 = nextis_xy_fetch ? nmicycle : n2177;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2187 = busreq_s ? n2098 : n2178;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2189 = busreq_s ? tstate : 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2190 = busreq_s ? mcycle : n2180;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2191 = busreq_s ? n2083 : n2181;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2192 = busreq_s ? n2085 : n2182;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2195 = busreq_s ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2196 = busreq_s ? n2043 : n2183;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2197 = busreq_s ? pre_xy_f_m : n2184;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2198 = busreq_s ? intcycle : n2185;
  /*# upstream/rtl/T80/T80.vhd:1345:57 */
  assign n2199 = busreq_s ? nmicycle : n2186;
  /*# upstream/rtl/T80/T80.vhd:1385:94 */
  assign n2200 = ~auto_wait_t2;
  /*# upstream/rtl/T80/T80.vhd:1385:77 */
  assign n2201 = n2200 & auto_wait;
  /*# upstream/rtl/T80/T80.vhd:1386:77 */
  assign n2203 = iorq_i & 1'b1;
  /*# upstream/rtl/T80/T80.vhd:1386:111 */
  assign n2204 = ~auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:1386:94 */
  assign n2205 = n2204 & n2203;
  /*# upstream/rtl/T80/T80.vhd:1385:101 */
  assign n2206 = n2201 | n2205;
  /*# upstream/rtl/T80/T80.vhd:1385:101 */
  assign n2207 = ~n2206;
  /*# upstream/rtl/T80/T80.vhd:1387:82 */
  assign n2209 = tstate + 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1385:57 */
  assign n2210 = n2207 ? n2209 : tstate;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2211 = t_res ? n2187 : n2098;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2212 = t_res ? n2189 : n2210;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2213 = t_res ? n2190 : mcycle;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2214 = t_res ? n2191 : n2083;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2215 = t_res ? n2192 : n2085;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2216 = n2105 & t_res;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2218 = t_res ? n2195 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2219 = t_res ? n2196 : n2043;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2220 = t_res ? n2197 : pre_xy_f_m;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2221 = t_res ? n2198 : intcycle;
  /*# upstream/rtl/T80/T80.vhd:1341:49 */
  assign n2222 = t_res ? n2199 : nmicycle;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2223 = n2103 ? n2098 : n2211;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2224 = n2103 ? tstate : n2212;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2225 = n2103 ? mcycle : n2213;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2226 = n2103 ? n2083 : n2214;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2227 = n2103 ? n2085 : n2215;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2228 = n2103 ? n2090 : n2107;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2230 = n2103 ? 1'b0 : n2218;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2232 = n2103 ? n2043 : n2219;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2233 = n2103 ? pre_xy_f_m : n2220;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2234 = n2103 ? intcycle : n2221;
  /*# upstream/rtl/T80/T80.vhd:1340:49 */
  assign n2235 = n2103 ? nmicycle : n2222;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2236 = n2099 ? n2098 : n2223;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2237 = n2099 ? tstate : n2224;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2238 = n2099 ? mcycle : n2225;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2239 = n2099 ? n2083 : n2226;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2240 = n2099 ? n2085 : n2227;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2241 = n2099 ? n2090 : n2228;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2242 = n2099 ? busack : n2230;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2243 = n2099 ? n2043 : n2232;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2244 = n2099 ? pre_xy_f_m : n2233;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2245 = n2099 ? intcycle : n2234;
  /*# upstream/rtl/T80/T80.vhd:1337:41 */
  assign n2246 = n2099 ? nmicycle : n2235;
  /*# upstream/rtl/T80/T80.vhd:1391:51 */
  assign n2248 = tstate == 3'b000;
  /*# upstream/rtl/T80/T80.vhd:1391:41 */
  assign n2250 = n2248 ? 1'b0 : n2236;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2251 = cen ? n2250 : n2339;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2252 = cen ? n2237 : tstate;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2253 = cen ? n2238 : mcycle;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2254 = cen ? n2239 : inte_ff1;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2255 = cen ? n2240 : inte_ff2;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2256 = cen ? n2241 : halt_ff;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2257 = cen ? n2044 : busreq_s;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2258 = cen ? n2242 : busack;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2259 = cen ? n2243 : n2043;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2260 = cen ? n2244 : pre_xy_f_m;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2261 = cen ? n2070 : no_btr;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2262 = cen ? n2047 : auto_wait_t1;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2263 = cen ? n2049 : auto_wait_t2;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2264 = cen ? n2245 : intcycle;
  /*# upstream/rtl/T80/T80.vhd:1304:33 */
  assign n2265 = cen ? n2246 : nmicycle;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2266 = dirset ? n2339 : n2251;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2267 = dirset ? tstate : n2252;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2268 = dirset ? mcycle : n2253;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2269 = dirset ? n2039 : n2254;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2270 = dirset ? n2038 : n2255;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2271 = dirset ? halt_ff : n2256;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2272 = dirset ? busreq_s : n2257;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2273 = dirset ? busack : n2258;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2274 = dirset ? nmi_s : n2259;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2275 = dirset ? pre_xy_f_m : n2260;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2276 = dirset ? no_btr : n2261;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2277 = dirset ? auto_wait_t1 : n2262;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2278 = dirset ? auto_wait_t2 : n2263;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2279 = dirset ? intcycle : n2264;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2280 = dirset ? nmicycle : n2265;
  /*# upstream/rtl/T80/T80.vhd:1295:25 */
  assign n2281 = dirset ? n2033_oldnmi_n : nmi_n;
  /*# upstream/rtl/T80/T80.vhd:1399:57 */
  assign n2330 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80.vhd:1399:46 */
  assign n2331 = n2330 & intcycle;
  /*# upstream/rtl/T80/T80.vhd:1399:26 */
  assign n2332 = n2331 ? 1'b1 : 1'b0;
  /*# upstream/rtl/T80/T80.vhd:142:16 */
  assign n2334 = {regs_n1884, regs_n1885};
  /*# upstream/rtl/T80/T80.vhd:143:16 */
  assign n2335 = {regs_n1886, regs_n1887};
  /*# upstream/rtl/T80/T80.vhd:144:16 */
  assign n2336 = {regs_n1888, regs_n1889};
  /*# upstream/rtl/T80/T80.vhd:161:16 */
  assign n2337 = {n1537, n1538};
  /*# upstream/rtl/T80/T80.vhd:195:16 */
  assign n2338 = {n1503, n2394, n1498, n2395, n1493};
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2339 <= 1'b1;
    else
      n2339 <= n2266;
  /*# upstream/rtl/T80/T80.vhd:1250:17 */
  assign n2340 = n2011 ? n2023 : n2341;
  /*# upstream/rtl/T80/T80.vhd:1250:17 */
  always @(posedge clk_n or posedge n2008)
    if (n2008)
      n2341 <= 1'b1;
    else
      n2341 <= n2340;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2342 <= 16'b0000000000000000;
    else
      n2342 <= n1376;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2343 <= 8'b00000000;
    else
      n2343 <= n1377;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2344 <= 8'b11111111;
    else
      n2344 <= n1378;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2345 <= 8'b11111111;
    else
      n2345 <= n1379;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2346 <= 8'b11111111;
    else
      n2346 <= n1380;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2347 <= 8'b11111111;
    else
      n2347 <= n1381;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2348 <= 8'b00000000;
    else
      n2348 <= n1382;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2349 <= 8'b00000000;
    else
      n2349 <= n1383;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2350 <= 16'b1111111111111111;
    else
      n2350 <= n1384;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2351 <= 16'b0000000000000000;
    else
      n2351 <= n1385;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  assign n2352 = clken ? n1576 : regaddra_r;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  always @(posedge clk_n)
    n2353 <= n2352;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  assign n2354 = clken ? n1590 : regaddrb_r;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  always @(posedge clk_n)
    n2355 <= n2354;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  assign n2356 = clken ? n1607 : regaddrc;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  always @(posedge clk_n)
    n2357 <= n2356;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2358 <= 1'b0;
    else
      n2358 <= n1386;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2359 <= 16'b0000000000000000;
    else
      n2359 <= n1387;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2360 <= 8'b00000000;
    else
      n2360 <= n1388;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2361 <= 2'b00;
    else
      n2361 <= n1389;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  assign n2362 = clken ? regbusa : regbusa_r;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  always @(posedge clk_n)
    n2363 <= n2362;
  /*# upstream/rtl/T80/T80.vhd:970:17 */
  assign n2364 = clken ? n1553 : mulu_prod32;
  /*# upstream/rtl/T80/T80.vhd:970:17 */
  always @(posedge clk_n)
    n2365 <= n2364;
  /*# upstream/rtl/T80/T80.vhd:970:17 */
  assign n2366 = n1556 ? n1552 : mulu_fakt1;
  /*# upstream/rtl/T80/T80.vhd:970:17 */
  always @(posedge clk_n)
    n2367 <= n2366;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2368 <= 3'b000;
    else
      n2368 <= n2267;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2369 <= 3'b001;
    else
      n2369 <= n2268;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2370 <= 1'b0;
    else
      n2370 <= n2269;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2371 <= 1'b0;
    else
      n2371 <= n2270;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2372 <= 1'b0;
    else
      n2372 <= n2271;
  /*# upstream/rtl/T80/T80.vhd:172:16 */
  assign n2373 = ~n2036;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  assign n2374 = n2373 ? n2272 : busreq_s;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n)
    n2375 <= n2374;
  initial
    n2375 = 1'b0;
  /*# upstream/rtl/T80/T80.vhd:173:16 */
  assign n2376 = ~n2036;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  assign n2377 = n2376 ? n2273 : busack;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n)
    n2378 <= n2377;
  initial
    n2378 = 1'b0;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2379 <= 1'b0;
    else
      n2379 <= n2274;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2380 <= 2'b00;
    else
      n2380 <= n1390;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2381 <= 2'b00;
    else
      n2381 <= n1391;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2382 <= 3'b000;
    else
      n2382 <= n2275;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2383 <= 1'b0;
    else
      n2383 <= n1392;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2384 <= 1'b0;
    else
      n2384 <= n2276;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2385 <= 1'b0;
    else
      n2385 <= n1393;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2386 <= 1'b0;
    else
      n2386 <= n1394;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2387 <= 1'b0;
    else
      n2387 <= n2277;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2388 <= 1'b0;
    else
      n2388 <= n2278;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  assign n2389 = clken ? n1630 : incdecz;
  /*# upstream/rtl/T80/T80.vhd:1002:17 */
  always @(posedge clk_n)
    n2390 <= n2389;
  /*# upstream/rtl/T80/T80.vhd:191:16 */
  assign n2391 = ~n450;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  assign n2392 = n2391 ? n1395 : last_b;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n)
    n2393 <= n2392;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2394 <= 1'b0;
    else
      n2394 <= n1399;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2395 <= 1'b0;
    else
      n2395 <= n1397;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2396 <= 8'b11111111;
    else
      n2396 <= n1400;
  /*# upstream/rtl/T80/T80.vhd:1178:17 */
  assign n2397 = clken ? n1999 : busb;
  /*# upstream/rtl/T80/T80.vhd:1178:17 */
  always @(posedge clk_n)
    n2398 <= n2397;
  /*# upstream/rtl/T80/T80.vhd:1178:17 */
  assign n2399 = clken ? n2000 : busa;
  /*# upstream/rtl/T80/T80.vhd:1178:17 */
  always @(posedge clk_n)
    n2400 <= n2399;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2401 <= 5'b00000;
    else
      n2401 <= n1401;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2402 <= 1'b0;
    else
      n2402 <= n1402;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2403 <= 1'b0;
    else
      n2403 <= n1403;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2404 <= 4'b0000;
    else
      n2404 <= n1404;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2405 <= 1'b0;
    else
      n2405 <= n1405;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2406 <= 1'b0;
    else
      n2406 <= n1406;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2407 <= 3'b000;
    else
      n2407 <= n1407;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2408 <= 1'b0;
    else
      n2408 <= n2279;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n or posedge n2036)
    if (n2036)
      n2409 <= 1'b0;
    else
      n2409 <= n2280;
  /*# upstream/rtl/T80/T80.vhd:438:17 */
  always @(posedge clk_n or posedge n450)
    if (n450)
      n2410 <= 1'b0;
    else
      n2410 <= n1408;
  /*# upstream/rtl/T80/T80.vhd:1276:26 */
  assign n2411 = ~n2036;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  assign n2412 = n2411 ? n2281 : n2033_oldnmi_n;
  /*# upstream/rtl/T80/T80.vhd:1294:17 */
  always @(posedge clk_n)
    n2413 <= n2412;
endmodule

module T80pa
  (input  RESET_n,
   input  CLK,
   input  CEN_p,
   input  CEN_n,
   input  WAIT_n,
   input  INT_n,
   input  NMI_n,
   input  BUSRQ_n,
   output M1_n,
   output MREQ_n,
   output IORQ_n,
   output RD_n,
   output WR_n,
   output RFSH_n,
   output HALT_n,
   output BUSAK_n,
   input  OUT0,
   output [15:0] A,
   input  [7:0] DI,
   output [7:0] DO,
   input  R800_mode,
   output [211:0] REG,
   input  DIRSet,
   input  [211:0] DIR);
  wire intcycle_n;
  wire [1:0] intcycled_n;
  wire iorq;
  wire noread;
  wire write;
  wire busak;
  wire [7:0] di_reg;
  wire [2:0] mcycle;
  wire [2:0] tstate;
  wire cen_pol;
  wire cen;
  wire n11;
  wire n12;
  localparam n13 = 1'b1;
  wire u0_n14;
  wire u0_n15;
  wire u0_n16;
  wire u0_n17;
  wire u0_n18;
  wire u0_n19;
  wire u0_n20;
  wire [15:0] u0_n21;
  wire [7:0] u0_n22;
  wire [2:0] u0_n23;
  wire [2:0] u0_n24;
  wire u0_n25;
  wire [211:0] u0_n28;
  wire \u0.inte ;
  wire \u0.stop ;
  wire n60;
  wire n61;
  wire n62;
  wire n64;
  wire n66;
  wire n68;
  wire n70;
  wire n72;
  wire n74;
  wire n75;
  wire n76;
  wire n78;
  wire n79;
  wire n80;
  wire n81;
  wire n82;
  wire n83;
  wire n84;
  wire n85;
  wire n87;
  wire n88;
  wire n90;
  wire n92;
  wire n93;
  wire [7:0] n94;
  wire n96;
  wire n98;
  wire n99;
  wire [1:0] n100;
  wire n101;
  wire n102;
  wire n103;
  wire n104;
  wire n105;
  wire n106;
  wire [1:0] n107;
  wire n109;
  wire n111;
  wire n113;
  wire [1:0] n115;
  wire n117;
  wire n119;
  wire n120;
  wire n121;
  wire n122;
  wire n124;
  wire n126;
  wire n127;
  wire n128;
  wire n129;
  wire n131;
  wire n132;
  wire n133;
  wire n135;
  wire n137;
  wire n139;
  wire n141;
  wire n143;
  wire n144;
  wire n145;
  wire n146;
  wire n147;
  wire [1:0] n148;
  wire n149;
  wire n150;
  wire n151;
  wire n152;
  wire n153;
  wire n154;
  wire n155;
  wire n156;
  wire n157;
  wire n158;
  wire n159;
  wire [1:0] n160;
  wire [7:0] n161;
  wire n163;
  wire n165;
  wire n167;
  wire n169;
  wire n171;
  wire [1:0] n172;
  wire [7:0] n174;
  wire n176;
  reg n185;
  reg n186;
  reg n187;
  reg n188;
  reg [1:0] n189;
  reg [7:0] n190;
  reg n191;
  wire [7:0] n8439;
  wire [211:0] n8440;
  assign M1_n = u0_n14; //(module output)
  assign MREQ_n = n185; //(module output)
  assign IORQ_n = n186; //(module output)
  assign RD_n = n187; //(module output)
  assign WR_n = n188; //(module output)
  assign RFSH_n = u0_n18; //(module output)
  assign HALT_n = u0_n19; //(module output)
  assign BUSAK_n = busak; //(module output)
  assign A = u0_n21; //(module output)
  assign DO = u0_n22; //(module output)
  assign REG = u0_n28; //(module output)
  /*# upstream/rtl/T80/T80pa.vhd:95:12 */
  assign intcycle_n = u0_n25; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:96:12 */
  assign intcycled_n = n189; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:97:12 */
  assign iorq = u0_n15; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:98:12 */
  assign noread = u0_n16; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:99:12 */
  assign write = u0_n17; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:100:12 */
  assign busak = u0_n20; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:101:12 */
  assign di_reg = n190; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:102:12 */
  assign mcycle = u0_n23; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:103:12 */
  assign tstate = u0_n24; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:104:12 */
  assign cen_pol = n191; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:105:12 */
  assign cen = n12; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:108:22 */
  assign n11 = ~cen_pol;
  /*# upstream/rtl/T80/T80pa.vhd:108:18 */
  assign n12 = CEN_p & n11;
  /*# upstream/rtl/T80/T80pa.vhd:134:24 */
  assign u0_n22 = n8439; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:135:24 */
  assign u0_n28 = n8440; // (signal)
  /*# upstream/rtl/T80/T80pa.vhd:111:5 */
  t80_Brtl_0_1_0_1_2_3_4_5_6_7 u0 (
    .reset_n(RESET_n),
    .clk_n(CLK),
    .cen(cen),
    .wait_n(1'b1),
    .int_n(INT_n),
    .nmi_n(NMI_n),
    .busrq_n(BUSRQ_n),
    .dinst(DI),
    .di(di_reg),
    .r800_mode(R800_mode),
    .out0(OUT0),
    .dirset(DIRSet),
    .dir(DIR),
    .m1_n(u0_n14),
    .iorq(u0_n15),
    .noread(u0_n16),
    .write(u0_n17),
    .rfsh_n(u0_n18),
    .halt_n(u0_n19),
    .busak_n(u0_n20),
    .a(u0_n21),
    .\do (n8439),
    .mc(u0_n23),
    .ts(u0_n24),
    .intcycle_n(u0_n25),
    .inte(),
    .stop(),
    .\reg (n8440));
  /*# upstream/rtl/T80/T80pa.vhd:148:24 */
  assign n60 = ~RESET_n;
  /*# upstream/rtl/T80/T80pa.vhd:155:43 */
  assign n61 = ~cen_pol;
  /*# upstream/rtl/T80/T80pa.vhd:155:31 */
  assign n62 = n61 & CEN_p;
  /*# upstream/rtl/T80/T80pa.vhd:157:27 */
  assign n64 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80pa.vhd:158:31 */
  assign n66 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80pa.vhd:157:17 */
  assign n68 = n81 ? 1'b1 : n185;
  /*# upstream/rtl/T80/T80pa.vhd:158:21 */
  assign n70 = n66 ? 1'b1 : n186;
  /*# upstream/rtl/T80/T80pa.vhd:158:21 */
  assign n72 = n66 ? 1'b1 : n187;
  /*# upstream/rtl/T80/T80pa.vhd:164:31 */
  assign n74 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80pa.vhd:164:39 */
  assign n75 = iorq & n74;
  /*# upstream/rtl/T80/T80pa.vhd:165:35 */
  assign n76 = ~write;
  /*# upstream/rtl/T80/T80pa.vhd:164:21 */
  assign n78 = n75 ? 1'b0 : n186;
  /*# upstream/rtl/T80/T80pa.vhd:164:21 */
  assign n79 = n75 ? write : n187;
  /*# upstream/rtl/T80/T80pa.vhd:164:21 */
  assign n80 = n75 ? n76 : n188;
  /*# upstream/rtl/T80/T80pa.vhd:157:17 */
  assign n81 = n66 & n64;
  /*# upstream/rtl/T80/T80pa.vhd:157:17 */
  assign n82 = n64 ? n70 : n78;
  /*# upstream/rtl/T80/T80pa.vhd:157:17 */
  assign n83 = n64 ? n72 : n79;
  /*# upstream/rtl/T80/T80pa.vhd:157:17 */
  assign n84 = n64 ? n188 : n80;
  /*# upstream/rtl/T80/T80pa.vhd:170:31 */
  assign n85 = cen_pol & CEN_n;
  /*# upstream/rtl/T80/T80pa.vhd:171:27 */
  assign n87 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80pa.vhd:172:32 */
  assign n88 = ~WAIT_n;
  /*# upstream/rtl/T80/T80pa.vhd:171:17 */
  assign n90 = n87 ? n88 : 1'b0;
  /*# upstream/rtl/T80/T80pa.vhd:176:27 */
  assign n92 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80pa.vhd:176:35 */
  assign n93 = busak & n92;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n94 = n154 ? DI : di_reg;
  /*# upstream/rtl/T80/T80pa.vhd:179:27 */
  assign n96 = mcycle == 3'b001;
  /*# upstream/rtl/T80/T80pa.vhd:180:31 */
  assign n98 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80pa.vhd:181:51 */
  assign n99 = intcycled_n[0]; // extract
  /*# upstream/rtl/T80/T80pa.vhd:181:55 */
  assign n100 = {n99, intcycle_n};
  /*# upstream/rtl/T80/T80pa.vhd:182:35 */
  assign n101 = ~intcycle_n;
  /*# upstream/rtl/T80/T80pa.vhd:183:35 */
  assign n102 = ~intcycle_n;
  /*# upstream/rtl/T80/T80pa.vhd:184:46 */
  assign n103 = intcycled_n[1]; // extract
  /*# upstream/rtl/T80/T80pa.vhd:180:21 */
  assign n104 = n98 ? n102 : n185;
  /*# upstream/rtl/T80/T80pa.vhd:180:21 */
  assign n105 = n98 ? n103 : n186;
  /*# upstream/rtl/T80/T80pa.vhd:180:21 */
  assign n106 = n98 ? n101 : n187;
  /*# upstream/rtl/T80/T80pa.vhd:180:21 */
  assign n107 = n98 ? n100 : intcycled_n;
  /*# upstream/rtl/T80/T80pa.vhd:186:31 */
  assign n109 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80pa.vhd:186:21 */
  assign n111 = n109 ? 1'b0 : n104;
  /*# upstream/rtl/T80/T80pa.vhd:186:21 */
  assign n113 = n109 ? 1'b1 : n106;
  /*# upstream/rtl/T80/T80pa.vhd:186:21 */
  assign n115 = n109 ? 2'b11 : n107;
  /*# upstream/rtl/T80/T80pa.vhd:191:31 */
  assign n117 = tstate == 3'b100;
  /*# upstream/rtl/T80/T80pa.vhd:191:21 */
  assign n119 = n117 ? 1'b1 : n111;
  /*# upstream/rtl/T80/T80pa.vhd:195:31 */
  assign n120 = ~noread;
  /*# upstream/rtl/T80/T80pa.vhd:195:46 */
  assign n121 = ~iorq;
  /*# upstream/rtl/T80/T80pa.vhd:195:37 */
  assign n122 = n121 & n120;
  /*# upstream/rtl/T80/T80pa.vhd:196:35 */
  assign n124 = tstate == 3'b001;
  /*# upstream/rtl/T80/T80pa.vhd:195:21 */
  assign n126 = n128 ? 1'b0 : n185;
  /*# upstream/rtl/T80/T80pa.vhd:195:21 */
  assign n127 = n129 ? write : n187;
  /*# upstream/rtl/T80/T80pa.vhd:195:21 */
  assign n128 = n124 & n122;
  /*# upstream/rtl/T80/T80pa.vhd:195:21 */
  assign n129 = n124 & n122;
  /*# upstream/rtl/T80/T80pa.vhd:201:31 */
  assign n131 = tstate == 3'b010;
  /*# upstream/rtl/T80/T80pa.vhd:202:35 */
  assign n132 = ~write;
  /*# upstream/rtl/T80/T80pa.vhd:201:21 */
  assign n133 = n131 ? n132 : n188;
  /*# upstream/rtl/T80/T80pa.vhd:204:31 */
  assign n135 = tstate == 3'b011;
  /*# upstream/rtl/T80/T80pa.vhd:204:21 */
  assign n137 = n135 ? 1'b1 : n126;
  /*# upstream/rtl/T80/T80pa.vhd:204:21 */
  assign n139 = n135 ? 1'b1 : n186;
  /*# upstream/rtl/T80/T80pa.vhd:204:21 */
  assign n141 = n135 ? 1'b1 : n127;
  /*# upstream/rtl/T80/T80pa.vhd:204:21 */
  assign n143 = n135 ? 1'b1 : n133;
  /*# upstream/rtl/T80/T80pa.vhd:179:17 */
  assign n144 = n96 ? n119 : n137;
  /*# upstream/rtl/T80/T80pa.vhd:179:17 */
  assign n145 = n96 ? n105 : n139;
  /*# upstream/rtl/T80/T80pa.vhd:179:17 */
  assign n146 = n96 ? n113 : n141;
  /*# upstream/rtl/T80/T80pa.vhd:179:17 */
  assign n147 = n96 ? n188 : n143;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n148 = n153 ? n115 : intcycled_n;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n149 = n85 ? n144 : n185;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n150 = n85 ? n145 : n186;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n151 = n85 ? n146 : n187;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n152 = n85 ? n147 : n188;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n153 = n96 & n85;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n154 = n93 & n85;
  /*# upstream/rtl/T80/T80pa.vhd:170:13 */
  assign n155 = n85 ? n90 : cen_pol;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n156 = n62 ? n68 : n149;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n157 = n62 ? n82 : n150;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n158 = n62 ? n83 : n151;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n159 = n62 ? n84 : n152;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n160 = n62 ? intcycled_n : n148;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n161 = n62 ? di_reg : n94;
  /*# upstream/rtl/T80/T80pa.vhd:155:13 */
  assign n163 = n62 ? 1'b1 : n155;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n165 = n60 ? 1'b1 : n156;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n167 = n60 ? 1'b1 : n157;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n169 = n60 ? 1'b1 : n158;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n171 = n60 ? 1'b1 : n159;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n172 = n60 ? intcycled_n : n160;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n174 = n60 ? 8'b00000000 : n161;
  /*# upstream/rtl/T80/T80pa.vhd:148:13 */
  assign n176 = n60 ? 1'b0 : n163;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n185 <= n165;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n186 <= n167;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n187 <= n169;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n188 <= n171;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n189 <= n172;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n190 <= n174;
  /*# upstream/rtl/T80/T80pa.vhd:147:9 */
  always @(posedge CLK)
    n191 <= n176;
endmodule

