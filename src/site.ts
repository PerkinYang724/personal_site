// Edit this file to change your name, bio, and links across the whole site.
export const SITE = {
  name: 'Perkin Yang',
  title: 'Perkin Yang',
  tagline: 'Writing, newsletter and projects, all in one place.',
  description: 'Writing, newsletter, and projects by Perkin Yang — all in one place.',
  email: 'yang.perkin0909@gmail.com',
  links: [
    { label: 'YouTube', href: 'https://www.youtube.com/@mrperkin0909' },
    { label: 'Substack', href: 'https://perkin0909.substack.com' },
    { label: 'GitHub', href: 'https://github.com/PerkinYang724' },
  ],
  // Paste your newsletter signup URL here (Substack, Buttondown, beehiiv, ConvertKit…).
  newsletterSignupUrl: 'https://perkin0909.substack.com/subscribe',
  // Your Substack. Paste the address (e.g. 'https://yourname.substack.com') and the latest posts
  // appear on the home page and the newsletter page. Leave url empty to hide the section.
  substack: {
    url: 'https://perkin0909.substack.com',
    kicker: 'Every morning on Substack',
    heading: 'Latest tech news',
    blurb: 'A short read every day on what just happened in AI and tech, and why it matters.',
    subscribeLabel: 'Subscribe free',
    archiveLabel: 'All posts on Substack',
  },
  // Reader comments at the end of each essay, stored in Supabase. Run supabase/comments.sql in your project
  // once, then paste the Project URL and the publishable (anon) key here. Both are safe to make public.
  // Leave them empty to keep comments off the site.
  comments: {
    supabaseUrl: 'https://mqchledvlxevilsymhul.supabase.co',
    supabaseKey: 'sb_publishable_jv1HghhX3ePPJssAPG7dSw_KGXUN8im',
  },
};
