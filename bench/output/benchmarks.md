Benchmark

Full benchmark run (2s warmup, 5s measurement, 1s memory per scenario). BK.16 uses a prebuilt reservation snapshot. Other scenarios include the work inside their timed function. Memory means cumulative process allocations, including garbage-collected memory. Results describe distinct workloads on the recorded machine; cross-scenario ratios are not before/after speedups.

## System

Benchmark suite executing on the following system:

<table style="width: 1%">
  <tr>
    <th style="width: 1%; white-space: nowrap">Operating System</th>
    <td>macOS</td>
  </tr><tr>
    <th style="white-space: nowrap">CPU Information</th>
    <td style="white-space: nowrap">Apple M5 Pro</td>
  </tr><tr>
    <th style="white-space: nowrap">Number of Available Cores</th>
    <td style="white-space: nowrap">4</td>
  </tr><tr>
    <th style="white-space: nowrap">Available Memory</th>
    <td style="white-space: nowrap">48 GB</td>
  </tr><tr>
    <th style="white-space: nowrap">Elixir Version</th>
    <td style="white-space: nowrap">1.20.4</td>
  </tr><tr>
    <th style="white-space: nowrap">Erlang Version</th>
    <td style="white-space: nowrap">29.0.4</td>
  </tr>
</table>

## Configuration

Benchmark suite executing with the following configuration:

<table style="width: 1%">
  <tr>
    <th style="width: 1%">:time</th>
    <td style="white-space: nowrap">5 s</td>
  </tr><tr>
    <th>:parallel</th>
    <td style="white-space: nowrap">1</td>
  </tr><tr>
    <th>:warmup</th>
    <td style="white-space: nowrap">2 s</td>
  </tr>
</table>

## Statistics



Run Time

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Deviation</th>
    <th style="text-align: right">Median</th>
    <th style="text-align: right">99th&nbsp;%</th>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.04 schedule expand 12 week business hours</td>
    <td style="white-space: nowrap; text-align: right">11954.67</td>
    <td style="white-space: nowrap; text-align: right">0.0836 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;19.09%</td>
    <td style="white-space: nowrap; text-align: right">0.0810 ms</td>
    <td style="white-space: nowrap; text-align: right">0.115 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.16 pool grid with 500 weighted reservations</td>
    <td style="white-space: nowrap; text-align: right">2149.03</td>
    <td style="white-space: nowrap; text-align: right">0.47 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;12.08%</td>
    <td style="white-space: nowrap; text-align: right">0.45 ms</td>
    <td style="white-space: nowrap; text-align: right">0.67 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.11 rrule daily 500 occurrences</td>
    <td style="white-space: nowrap; text-align: right">1378.90</td>
    <td style="white-space: nowrap; text-align: right">0.73 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;8.56%</td>
    <td style="white-space: nowrap; text-align: right">0.71 ms</td>
    <td style="white-space: nowrap; text-align: right">0.89 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.12 rrule weekly byday 500 occurrences</td>
    <td style="white-space: nowrap; text-align: right">1279.33</td>
    <td style="white-space: nowrap; text-align: right">0.78 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;8.84%</td>
    <td style="white-space: nowrap; text-align: right">0.76 ms</td>
    <td style="white-space: nowrap; text-align: right">0.95 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.08 validate request across 100 hosts</td>
    <td style="white-space: nowrap; text-align: right">948.57</td>
    <td style="white-space: nowrap; text-align: right">1.05 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;4.71%</td>
    <td style="white-space: nowrap; text-align: right">1.05 ms</td>
    <td style="white-space: nowrap; text-align: right">1.28 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.15 availability eligible pool request</td>
    <td style="white-space: nowrap; text-align: right">946.73</td>
    <td style="white-space: nowrap; text-align: right">1.06 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;4.39%</td>
    <td style="white-space: nowrap; text-align: right">1.05 ms</td>
    <td style="white-space: nowrap; text-align: right">1.21 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.09 decide accepted request with assignment</td>
    <td style="white-space: nowrap; text-align: right">916.69</td>
    <td style="white-space: nowrap; text-align: right">1.09 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;4.37%</td>
    <td style="white-space: nowrap; text-align: right">1.08 ms</td>
    <td style="white-space: nowrap; text-align: right">1.28 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.02 interval subtract 1k busy intervals</td>
    <td style="white-space: nowrap; text-align: right">664.16</td>
    <td style="white-space: nowrap; text-align: right">1.51 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;7.14%</td>
    <td style="white-space: nowrap; text-align: right">1.51 ms</td>
    <td style="white-space: nowrap; text-align: right">1.87 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.14 jscalendar group 500 events</td>
    <td style="white-space: nowrap; text-align: right">574.39</td>
    <td style="white-space: nowrap; text-align: right">1.74 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;5.00%</td>
    <td style="white-space: nowrap; text-align: right">1.74 ms</td>
    <td style="white-space: nowrap; text-align: right">2.04 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.05 availability one host 8 weeks</td>
    <td style="white-space: nowrap; text-align: right">526.29</td>
    <td style="white-space: nowrap; text-align: right">1.90 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;8.60%</td>
    <td style="white-space: nowrap; text-align: right">1.82 ms</td>
    <td style="white-space: nowrap; text-align: right">2.32 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.01 interval merge 2k intervals</td>
    <td style="white-space: nowrap; text-align: right">477.09</td>
    <td style="white-space: nowrap; text-align: right">2.10 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;23.07%</td>
    <td style="white-space: nowrap; text-align: right">1.88 ms</td>
    <td style="white-space: nowrap; text-align: right">3.45 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.03 slotting 8 week free interval</td>
    <td style="white-space: nowrap; text-align: right">344.41</td>
    <td style="white-space: nowrap; text-align: right">2.90 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;11.99%</td>
    <td style="white-space: nowrap; text-align: right">2.84 ms</td>
    <td style="white-space: nowrap; text-align: right">4.03 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.06 availability collective 10 hosts</td>
    <td style="white-space: nowrap; text-align: right">320.90</td>
    <td style="white-space: nowrap; text-align: right">3.12 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;5.03%</td>
    <td style="white-space: nowrap; text-align: right">3.10 ms</td>
    <td style="white-space: nowrap; text-align: right">3.59 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.13 ics freebusy 500 periods</td>
    <td style="white-space: nowrap; text-align: right">244.66</td>
    <td style="white-space: nowrap; text-align: right">4.09 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;4.10%</td>
    <td style="white-space: nowrap; text-align: right">4.06 ms</td>
    <td style="white-space: nowrap; text-align: right">4.86 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.07 availability pool 100 hosts</td>
    <td style="white-space: nowrap; text-align: right">118.41</td>
    <td style="white-space: nowrap; text-align: right">8.45 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;6.29%</td>
    <td style="white-space: nowrap; text-align: right">8.24 ms</td>
    <td style="white-space: nowrap; text-align: right">10.21 ms</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.10 assignment weighted 1k resources</td>
    <td style="white-space: nowrap; text-align: right">58.49</td>
    <td style="white-space: nowrap; text-align: right">17.10 ms</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;9.27%</td>
    <td style="white-space: nowrap; text-align: right">18.09 ms</td>
    <td style="white-space: nowrap; text-align: right">20.95 ms</td>
  </tr>

</table>


Run Time Comparison

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Slower</th>
  <tr>
    <td style="white-space: nowrap">BK.04 schedule expand 12 week business hours</td>
    <td style="white-space: nowrap;text-align: right">11954.67</td>
    <td>&nbsp;</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.16 pool grid with 500 weighted reservations</td>
    <td style="white-space: nowrap; text-align: right">2149.03</td>
    <td style="white-space: nowrap; text-align: right">5.56x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.11 rrule daily 500 occurrences</td>
    <td style="white-space: nowrap; text-align: right">1378.90</td>
    <td style="white-space: nowrap; text-align: right">8.67x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.12 rrule weekly byday 500 occurrences</td>
    <td style="white-space: nowrap; text-align: right">1279.33</td>
    <td style="white-space: nowrap; text-align: right">9.34x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.08 validate request across 100 hosts</td>
    <td style="white-space: nowrap; text-align: right">948.57</td>
    <td style="white-space: nowrap; text-align: right">12.6x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.15 availability eligible pool request</td>
    <td style="white-space: nowrap; text-align: right">946.73</td>
    <td style="white-space: nowrap; text-align: right">12.63x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.09 decide accepted request with assignment</td>
    <td style="white-space: nowrap; text-align: right">916.69</td>
    <td style="white-space: nowrap; text-align: right">13.04x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.02 interval subtract 1k busy intervals</td>
    <td style="white-space: nowrap; text-align: right">664.16</td>
    <td style="white-space: nowrap; text-align: right">18.0x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.14 jscalendar group 500 events</td>
    <td style="white-space: nowrap; text-align: right">574.39</td>
    <td style="white-space: nowrap; text-align: right">20.81x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.05 availability one host 8 weeks</td>
    <td style="white-space: nowrap; text-align: right">526.29</td>
    <td style="white-space: nowrap; text-align: right">22.71x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.01 interval merge 2k intervals</td>
    <td style="white-space: nowrap; text-align: right">477.09</td>
    <td style="white-space: nowrap; text-align: right">25.06x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.03 slotting 8 week free interval</td>
    <td style="white-space: nowrap; text-align: right">344.41</td>
    <td style="white-space: nowrap; text-align: right">34.71x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.06 availability collective 10 hosts</td>
    <td style="white-space: nowrap; text-align: right">320.90</td>
    <td style="white-space: nowrap; text-align: right">37.25x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.13 ics freebusy 500 periods</td>
    <td style="white-space: nowrap; text-align: right">244.66</td>
    <td style="white-space: nowrap; text-align: right">48.86x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.07 availability pool 100 hosts</td>
    <td style="white-space: nowrap; text-align: right">118.41</td>
    <td style="white-space: nowrap; text-align: right">100.96x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">BK.10 assignment weighted 1k resources</td>
    <td style="white-space: nowrap; text-align: right">58.49</td>
    <td style="white-space: nowrap; text-align: right">204.39x</td>
  </tr>

</table>



Memory Usage

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Factor</th>
  </tr>
  <tr>
    <td style="white-space: nowrap">BK.04 schedule expand 12 week business hours</td>
    <td style="white-space: nowrap">0.187 MB</td>
    <td>&nbsp;</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.16 pool grid with 500 weighted reservations</td>
    <td style="white-space: nowrap">1.20 MB</td>
    <td>6.38x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.11 rrule daily 500 occurrences</td>
    <td style="white-space: nowrap">1.65 MB</td>
    <td>8.8x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.12 rrule weekly byday 500 occurrences</td>
    <td style="white-space: nowrap">1.71 MB</td>
    <td>9.13x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.08 validate request across 100 hosts</td>
    <td style="white-space: nowrap">2.01 MB</td>
    <td>10.73x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.15 availability eligible pool request</td>
    <td style="white-space: nowrap">2.01 MB</td>
    <td>10.74x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.09 decide accepted request with assignment</td>
    <td style="white-space: nowrap">2.11 MB</td>
    <td>11.26x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.02 interval subtract 1k busy intervals</td>
    <td style="white-space: nowrap">3.38 MB</td>
    <td>18.05x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.14 jscalendar group 500 events</td>
    <td style="white-space: nowrap">2.84 MB</td>
    <td>15.16x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.05 availability one host 8 weeks</td>
    <td style="white-space: nowrap">5.14 MB</td>
    <td>27.41x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.01 interval merge 2k intervals</td>
    <td style="white-space: nowrap">4.65 MB</td>
    <td>24.8x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.03 slotting 8 week free interval</td>
    <td style="white-space: nowrap">9.10 MB</td>
    <td>48.55x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.06 availability collective 10 hosts</td>
    <td style="white-space: nowrap">7.28 MB</td>
    <td>38.85x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.13 ics freebusy 500 periods</td>
    <td style="white-space: nowrap">3.97 MB</td>
    <td>21.19x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.07 availability pool 100 hosts</td>
    <td style="white-space: nowrap">19.54 MB</td>
    <td>104.26x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">BK.10 assignment weighted 1k resources</td>
    <td style="white-space: nowrap">41.13 MB</td>
    <td>219.42x</td>
  </tr>
</table>