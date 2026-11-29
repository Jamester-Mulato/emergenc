/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./design/lgu.html', './design/app.js'],
  theme: {
    extend: {
      colors: {
        canvas: '#F5F7F4',
        surface: '#FFFFFF',
        'surface-muted': '#EFF4F0',
        ink: '#0B1F16',
        'ink-2': '#34483C',
        muted: '#5F7268',
        line: '#E1E9E3',
        emerald: { DEFAULT: '#0A6B3D', deep: '#074D2B', soft: '#E7F4EC' },
        lime: { DEFAULT: '#C7F26A', ink: '#2E4D0E' },
        forest: { DEFAULT: '#08251A', 2: '#0D3526', 3: '#12432F' },
        danger: { DEFAULT: '#D92D20', soft: '#FDECEA' },
        amber: { DEFAULT: '#B45309', soft: '#FFF4E5' },
        info: { DEFAULT: '#1D4ED8', soft: '#EAF0FF' }
      },
      fontFamily: {
        display: ['"Plus Jakarta Sans"', 'system-ui', 'sans-serif'],
        body: ['Inter', 'system-ui', 'sans-serif']
      },
      boxShadow: {
        soft: '0 1px 2px rgba(11,31,22,.04), 0 12px 30px rgba(11,31,22,.06)',
        panel: '0 2px 6px rgba(11,31,22,.05), 0 24px 60px rgba(11,31,22,.09)',
        float: '0 18px 50px rgba(11,31,22,.18)'
      },
      borderRadius: {
        card: '20px',
        hero: '26px',
        sheet: '28px'
      },
      keyframes: {
        screenIn: {
          '0%': { opacity: '0', transform: 'translateY(5px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' }
        }
      },
      animation: {
        'screen-in': 'screenIn .3s cubic-bezier(.2,.8,.2,1)'
      }
    }
  },
  plugins: []
};
