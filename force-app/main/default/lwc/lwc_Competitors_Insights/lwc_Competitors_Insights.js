import { LightningElement, track } from 'lwc';
import getCompetitorData from '@salesforce/apex/LWC_Competitors_Insights_LCC.getCompetitorData';
import ChartJS from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';

export default class CompetitorInsights extends LightningElement {
    chart;
    chartjsInitialized = false;
    chartData = {};
    tableData = [];
    @track SelectedDateField = 'SystemModstamp';
    @track showChart = false;
    

    // Default range: last 6 months → today
    @track fromDate = this.getPastMonths(6);
    @track toDate = this.getTodayDate();

    get dateFieldOptions() {
        return [
            { label: 'Created Date', value: 'CreatedDate' },
            { label: 'Last Modified Date', value: 'SystemModstamp' }
        ];
    }
   selectedSegment = 'ALL';
    get segmentOptions() {
        return [
            { label: 'ALL SEGMENTS', value: 'ALL' },
            { label: 'VIP DIAMOND / VIP KEYACCOUNT', value: 'VIP_DIA_KEY' },
            { label: 'OTHER SEGMENTS (VIP, NORMAL1, NORMAL2, NORMAL3, INACTIVE_3M, NO_VALUE)', value: 'OTHERS' }
        ];
    }
    handleSegmentChange(event) {
    this.selectedSegment = event.detail.value;
    this.loadChartData();
    }
     handleDateFieldChange(event) {
        this.SelectedDateField = event.detail.value;
        this.loadChartData();
    }

    handleFromDate(event) {
        this.fromDate = event.target.value;
        this.loadChartData();
    }

    handleToDate(event) {
        this.toDate = event.target.value;
        this.loadChartData();
    }

    renderedCallback() {
        if (this.chartjsInitialized) return;
        this.chartjsInitialized = true;

        loadScript(this, ChartJS)
            .then(() => {
                // Load chart data once with defaults
                this.loadChartData();
            })
            .catch(error => {
                console.error('❌ Error loading ChartJS:', error);
            });
    }

    loadChartData() {
        if (!this.fromDate || !this.toDate) return;
        this.showChart = false;

        getCompetitorData({ fromDate: this.fromDate, toDate: this.toDate ,selectedDateField: this.SelectedDateField, segment: this.selectedSegment })
            .then(result => {
                this.processData(result);
                 this.showChart = true;
                setTimeout(() => {
                 this.renderChart();
                }, 100);
            })
            
            .catch(error => {
                console.error('❌ Error loading Apex data:', error);
            });
    }

    processData(data) {
        this.tableData = data.map(d => ({
            country: d.countryName,
            checked: d.yesCount,
            unchecked: d.noCount,
            percentage: d.percentage,
            total: d.totalCount,
            rowClass: ''
        }));

        const totalChecked = this.tableData.reduce((sum, row) => sum + row.checked, 0);
        const totalUnchecked = this.tableData.reduce((sum, row) => sum + row.unchecked, 0);
        const grandTotal = totalChecked + totalUnchecked;
        const totalPercentage = grandTotal > 0 ? Math.round((totalChecked / grandTotal) * 100) : 0;

        this.tableData.push({
            country: 'Total',
            checked: totalChecked,
            unchecked: totalUnchecked,
            percentage: totalPercentage,
            total: grandTotal,
            rowClass: 'total-row'
        });

        const filtered = this.tableData.filter(d => d.country !== 'Total');
        this.chartData = {
            countries: filtered.map(d => d.country),
            checkedCounts: filtered.map(d => d.checked),
            totals: filtered.map(d => d.total)
        };
    }

    renderChart() {
        const ctx = this.template.querySelector('canvas').getContext('2d');
        if (this.chart) this.chart.destroy();

        this.chart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: this.chartData.countries,
                datasets: [
                    {
                        label: 'Has Competitors',
                        backgroundColor: ['#0070C0', '#FFA500', '#28A745', '#DC3545', '#6F42C1'],
                        data: this.chartData.checkedCounts,
                        yAxisID: 'y'
                    }
                ],
                totals: this.chartData.totals
            },
            options: {
                responsive: false,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    title: {
                        display: true,
                        text: `Competitors Insight `,
                        align: 'center',
                        font: { size: 18, weight: 'bold' }
                    },
                    tooltip: {
                        enabled: true,
                        filter: () => true,
                        callbacks: {
                            title: context => context[0].label,
                            label: context => {
                                const value = context.raw;
                                const idx = context.dataIndex;
                                const totals = context.chart.config.data.totals || [];
                                const total = totals[idx] || value;
                                const percentage = total > 0 ? ((value / total) * 100).toFixed(1) : '0.0';
                                return ` ${value} (${percentage}%) of ${total}`;
                            }
                        }
                    }
                },
                scales: {
                    x: { title: { display: true, text: 'Country' }, ticks: { autoSkip: false } },
                    y: { beginAtZero: true, title: { display: true, text: 'Competitors (Counts)' } }
                }
            }
        });
    }

    getTodayDate() {
        const today = new Date();
        return today.toISOString().split('T')[0];
    }

    // ✅ New helper: subtract months instead of days
    getPastMonths(monthsAgo) {
        const past = new Date();
        past.setMonth(past.getMonth() - monthsAgo);
        return past.toISOString().split('T')[0];
    }
}