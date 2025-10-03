-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Oct 03, 2025 at 10:57 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_selflearn`
--

-- --------------------------------------------------------

--
-- Table structure for table `employ`
--

CREATE TABLE `employ` (
  `id` int(11) NOT NULL,
  `Em_Name` varchar(100) NOT NULL,
  `code` int(10) NOT NULL,
  `Em_imges` varchar(500) NOT NULL,
  `department_id` int(100) NOT NULL,
  `manager_id` int(11) DEFAULT NULL,
  `role` enum('employee','manager','admin','manager2') NOT NULL DEFAULT 'employee',
  `username` varchar(100) NOT NULL,
  `password` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `employ`
--

INSERT INTO `employ` (`id`, `Em_Name`, `code`, `Em_imges`, `department_id`, `manager_id`, `role`, `username`, `password`, `created_at`) VALUES
(1, 'สมชาย ใจดี', 1023, 'https://i.pravatar.cc/150?img=1', 1, 1, 'employee', 'employ', '1234', '2025-08-29 08:55:01'),
(2, 'กมลวรรณ แสงทอง', 2045, 'https://i.pravatar.cc/150?img=2', 1, 2, 'manager', 'manager', '1234', '2025-08-29 08:55:01'),
(3, 'อนุชา สุขสบาย', 3098, 'https://i.pravatar.cc/150?img=3', 0, NULL, 'admin', 'admin', '1234', '2025-08-29 08:55:01'),
(4, 'พิมพ์ชนก พูลสุข', 4512, 'https://i.pravatar.cc/150?img=4', 1, 1, 'employee', 'employ2', '1234', '2025-08-29 08:55:01'),
(5, 'วีรพล เก่งกาจ', 5890, 'https://i.pravatar.cc/150?img=5', 1, NULL, 'manager2', 'manager2', '1234', '2025-08-29 08:55:01');

-- --------------------------------------------------------

--
-- Table structure for table `learning_topics`
--

CREATE TABLE `learning_topics` (
  `id` int(11) NOT NULL,
  `title` varchar(500) NOT NULL,
  `textDetail` varchar(500) DEFAULT NULL,
  `default_hours` int(11) DEFAULT 0,
  `fcCompetency` varchar(500) NOT NULL,
  `courseCode` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `learning_topics`
--

INSERT INTO `learning_topics` (`id`, `title`, `textDetail`, `default_hours`, `fcCompetency`, `courseCode`) VALUES
(1, 'อบรมความปลอดภัยในการทำงาน', 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, 'Safety Competency', 'SAFE101'),
(2, 'พื้นฐาน Python', 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, 'Programming', 'PYT101');

-- --------------------------------------------------------

--
-- Table structure for table `report_version`
--

CREATE TABLE `report_version` (
  `id` int(11) NOT NULL,
  `report_id` int(11) NOT NULL,
  `version_no` int(11) NOT NULL,
  `textdetail` varchar(500) NOT NULL,
  `hours` int(11) NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  `comment` int(11) NOT NULL,
  `images` text NOT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` enum('รออนุมัติ','อนุมัติ','ไม่อนุมัติ') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `self_learning`
--

CREATE TABLE `self_learning` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `topic_id` int(11) NOT NULL,
  `textDetail` varchar(500) NOT NULL,
  `hours` int(11) NOT NULL,
  `startDate` date NOT NULL,
  `endDate` date NOT NULL,
  `status` enum('รออนุมัติ','อนุมัติ','ไม่อนุมัติ') NOT NULL DEFAULT 'รออนุมัติ',
  `comment` varchar(500) DEFAULT NULL,
  `images` text DEFAULT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `version_count` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `self_learning`
--

INSERT INTO `self_learning` (`id`, `user_id`, `topic_id`, `textDetail`, `hours`, `startDate`, `endDate`, `status`, `comment`, `images`, `createdAt`, `version_count`) VALUES
(30, 4, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 20, '2025-09-16', '2025-09-16', 'รออนุมัติ', NULL, '[\"/uploads/ntlsn3tyoeows4waj25lubvi3.jpg\"]', '2025-09-16 08:30:05', 0),
(31, 4, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-09-17', '2025-09-17', 'รออนุมัติ', NULL, '[\"/uploads/ejtkleuv5iqrshofld60cjuiy.jpg\"]', '2025-09-16 08:38:48', 0),
(36, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-09-17', '2025-09-17', 'อนุมัติ', 'กูด', '[\"/uploads/m9z9rjk3qn5o17na2tq3g4p16.jpg\"]', '2025-09-22 07:16:24', 0),
(38, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 8, '2025-09-17', '2025-09-17', 'ไม่อนุมัติ', '', '[\"/uploads/xn8pu3cu1tkhgrwv5xiq25qrd.jpg\"]', '2025-10-02 09:28:50', 0),
(41, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย 3', 9, '2025-09-23', '2025-09-23', 'ไม่อนุมัติ', '', '[\"/uploads/xoqes87gmqlj6afbchcqy1d57.jpg\"]', '2025-10-02 09:28:45', 0),
(44, 1, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-09-24', '2025-09-24', 'อนุมัติ', 'good', '[\"/uploads/be7kfqx0wf2ibl1fqezgq3vaa.jpg\"]', '2025-09-24 03:05:32', 0),
(45, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-09-24', '2025-09-24', 'อนุมัติ', 'good', '[\"/uploads/fku1x158k79xykp3o5thlncgt.svg.png\",\"/uploads/ti1sp846d1enqkmyfyd8wopqy.jpg\",\"/uploads/ofllziq3ig85k7hbqsyp3wy67.jpg\",\"/uploads/egt6xabqyxsyiwgrzgkpd3twn.jpg\",\"/uploads/j3xltbrwm8w93ojtkefx48wtf.jpg\"]', '2025-09-24 03:09:44', 0),
(46, 1, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-09-24', '2025-09-24', 'อนุมัติ', 'd', '[\"/uploads/toqgepei4zitqgdhq7gsgub1z.jpg\"]', '2025-09-24 03:17:51', 0),
(54, 2, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น 2', 6, '2025-09-30', '2025-09-30', 'ไม่อนุมัติ', '', '[\"/uploads/qwqbscre96cz0gfvydm16zrni\"]', '2025-10-03 02:17:50', 0),
(80, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย 2', 6, '2025-09-30', '2025-09-30', 'อนุมัติ', NULL, '[\"/uploads/jrfxy9gyif7v6ozpc5bq0h3x6.pdf\"]', '2025-09-30 06:47:36', 0),
(81, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย 2', 6, '2025-09-30', '2025-09-30', 'ไม่อนุมัติ', '', NULL, '2025-10-02 09:28:41', 0),
(82, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย 2', 6, '2025-09-30', '2025-09-30', 'ไม่อนุมัติ', '', '[\"/uploads/dzdq4iclusvtyazjrsqluexwv.pdf\"]', '2025-10-02 07:57:51', 0),
(83, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย 2', 6, '2025-09-30', '2025-09-30', 'อนุมัติ', '', '[\"/uploads/qe6mofh44pu1hrkn1lwkfmet0.pdf\",\"/uploads/pghtj4fu0b54h7xvyfx8rfghu.pdf\"]', '2025-10-02 07:38:21', 0),
(101, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-01', '2025-10-01', 'รออนุมัติ', NULL, '[\"/uploads/jj0v56sli3fjs0k5h7wotuknb.pdf\"]', '2025-10-01 03:56:19', 0),
(111, 1, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-10-03', '2025-10-03', 'รออนุมัติ', NULL, '[\"/uploads/u05ra95o3zydl7g4u40qy2cos.pdf\"]', '2025-10-02 18:10:55', 0),
(112, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-10', '2025-10-10', 'รออนุมัติ', NULL, '[\"/uploads/xm2si4v3m2watpht9ksoka0kw.pdf\"]', '2025-10-02 18:13:55', 0),
(113, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-03', '2025-10-03', 'รออนุมัติ', NULL, '[\"/uploads/ud3xt5t6p98l2blp2t18gawon.pdf\"]', '2025-10-02 18:18:13', 0),
(114, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-03', '2025-10-03', 'รออนุมัติ', NULL, '[\"/uploads/g89ih799jxddi9pksjegkhms6.pdf\"]', '2025-10-02 18:20:43', 0),
(115, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-03', '2025-10-03', 'รออนุมัติ', NULL, '[\"/uploads/n1ugl0068iemfjy3zfr63ytho.pdf\"]', '2025-10-02 18:21:50', 0),
(116, 1, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-10-03', '2025-10-03', 'ไม่อนุมัติ', 'bad', '[\"/uploads/w3819e8442ird6sxecwfhg8eg.pdf\"]', '2025-10-03 08:31:40', 0),
(117, 1, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-10-11', '2025-10-11', 'ไม่อนุมัติ', '', '[\"/uploads/udgfn3ihzc2lggs0bbee23fv3.pdf\"]', '2025-10-03 08:28:01', 0),
(118, 1, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-03', '2025-10-03', 'ไม่อนุมัติ', '', '[\"/uploads/vma6t2t6zy4d4w0cch02n84p8.pdf\"]', '2025-10-03 08:24:58', 0),
(119, 2, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-24', '2025-10-24', 'อนุมัติ', '', '[\"/uploads/rds1oxmibfsk3jj37ta6nwzmb.pdf\"]', '2025-10-03 02:17:39', 0),
(126, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 8, '2025-10-04', '2025-10-04', 'ไม่อนุมัติ', '', '[\"/uploads/woa4fnesluxuuuwnbjv40f41z.pdf\",\"/uploads/w2b4r49bhvl74dvzf2kdjzhzy.pdf\"]', '2025-10-03 06:34:53', 0),
(128, 2, 2, 'เรียนรู้การเขียนโค้ดและแก้ปัญหาเบื้องต้น', 6, '2025-10-11', '2025-10-11', 'รออนุมัติ', NULL, '[\"/uploads/rueplt5j0rx2ik05fpfp0j6ei.pdf\"]', '2025-10-03 07:53:41', 0),
(129, 2, 1, 'เรียนรู้เรื่องอุบัติเหตุและความปลอดภัย', 6, '2025-10-10', '2025-10-10', 'รออนุมัติ', NULL, '[\"/uploads/mtzh708ev8x3yokd4qvftp0b3.pdf\"]', '2025-10-03 07:55:25', 0);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `employ`
--
ALTER TABLE `employ`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD UNIQUE KEY `code` (`code`,`Em_imges`) USING BTREE,
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `learning_topics`
--
ALTER TABLE `learning_topics`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `report_version`
--
ALTER TABLE `report_version`
  ADD PRIMARY KEY (`id`),
  ADD KEY `report_id` (`report_id`);

--
-- Indexes for table `self_learning`
--
ALTER TABLE `self_learning`
  ADD PRIMARY KEY (`id`),
  ADD KEY `topic_id` (`topic_id`),
  ADD KEY `user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `employ`
--
ALTER TABLE `employ`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `learning_topics`
--
ALTER TABLE `learning_topics`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `report_version`
--
ALTER TABLE `report_version`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `self_learning`
--
ALTER TABLE `self_learning`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=130;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `report_version`
--
ALTER TABLE `report_version`
  ADD CONSTRAINT `report_version_ibfk_1` FOREIGN KEY (`report_id`) REFERENCES `self_learning` (`id`);

--
-- Constraints for table `self_learning`
--
ALTER TABLE `self_learning`
  ADD CONSTRAINT `self_learning_ibfk_1` FOREIGN KEY (`topic_id`) REFERENCES `learning_topics` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `self_learning_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `employ` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
