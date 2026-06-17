import { LightningElement, track, wire } from 'lwc';
import ChartJS from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';
import getSummary from '@salesforce/apex/Betsson_KAM_Portfolio_Updated_SVC.getSummary';

export default class KamPortfolioUpdatedSummary extends LightningElement {
    chartInitialized = false;
    chart;

    @track summary = {
        total: 0,
        filled: 0,
        empty: 0,
        percentFilled: 0,
        percentEmpty: 0,
        percentFilledFormatted: '0.00',
        percentEmptyFormatted: '0.00'
    };

   @wire(getSummary)
    wiredSummary({ data, error }) {
        if (data) {
            const filled = Number(data.percentFilled);
            const empty = Number(data.percentEmpty);

            this.summary = {
                ...data,
                percentFilled: filled,
                percentEmpty: empty,
                percentFilledFormatted: filled.toFixed(2),
                percentEmptyFormatted: empty.toFixed(2)
            };

            if (this.chartInitialized) {
                this.renderChart();
            }
        } else if (error) {
            console.error(error);
        }
    }

    renderedCallback() {
        if (this.chartInitialized) return;
        this.chartInitialized = true;

        loadScript(this, ChartJS)
            .then(() => {
                this.renderChart();
            })
            .catch(error => {
                console.error(error);
            });
    }

   renderChart() {
        const canvas = this.template.querySelector('canvas.donutChart');
        if (!canvas) return;

        if (this.chart) {
            this.chart.destroy();
        }

        this.chart = new Chart(canvas, {
            type: 'doughnut',
            data: {
                labels: ['Filled', 'Empty'],
                datasets: [
                    {
                        data: [this.summary.percentFilled, this.summary.percentEmpty],
                        backgroundColor: ['#28a745', '#dc3545']
                    }
                ]
            },
            options: {
                responsive: false,
                plugins: {
                    legend: { position: 'bottom' }
                }
            }
        });
    }
}